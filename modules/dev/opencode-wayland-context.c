#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <sys/wait.h>
#include <unistd.h>
#include <wayland-client.h>
#include "security-context-v1-client-protocol.h"

struct context_state {
  struct wp_security_context_manager_v1 *manager;
};

static void handle_global(void *data, struct wl_registry *registry, uint32_t name, const char *interface, uint32_t version) {
  struct context_state *state = data;
  if (strcmp(interface, wp_security_context_manager_v1_interface.name) == 0) {
    state->manager = wl_registry_bind(registry, name, &wp_security_context_manager_v1_interface, 1);
  }
}

static void handle_global_remove(void *data, struct wl_registry *registry, uint32_t name) {
}

static const struct wl_registry_listener registry_listener = {
  .global = handle_global,
  .global_remove = handle_global_remove,
};

int main(int argc, char **argv) {
  if (argc < 6 || strcmp(argv[4], "--") != 0) {
    fprintf(stderr, "usage: %s SOCKET ENGINE APP_ID -- COMMAND [ARG...]\n", argv[0]);
    return 2;
  }

  const char *socket_path = argv[1];
  const char *engine = argv[2];
  const char *app_id = argv[3];
  char **command = &argv[5];

  const char *runtime_dir = getenv("XDG_RUNTIME_DIR");
  if (runtime_dir == NULL || *runtime_dir == '\0') {
    fprintf(stderr, "opencode-wayland-context: XDG_RUNTIME_DIR is not set\n");
    return 2;
  }

  struct wl_display *display = wl_display_connect(NULL);
  if (display == NULL) {
    fprintf(stderr, "opencode-wayland-context: cannot connect to Wayland display\n");
    return 2;
  }

  struct context_state state = {0};
  struct wl_registry *registry = wl_display_get_registry(display);
  wl_registry_add_listener(registry, &registry_listener, &state);
  if (wl_display_roundtrip(display) < 0 || state.manager == NULL) {
    fprintf(stderr, "opencode-wayland-context: compositor does not offer wp_security_context_manager_v1\n");
    wl_display_disconnect(display);
    return 2;
  }
  wl_registry_destroy(registry);

  struct sockaddr_un address = {0};
  address.sun_family = AF_UNIX;
  if (strlen(socket_path) >= sizeof(address.sun_path)) {
    fprintf(stderr, "opencode-wayland-context: socket path is too long\n");
    wl_display_disconnect(display);
    return 2;
  }
  memcpy(address.sun_path, socket_path, strlen(socket_path) + 1);

  const int listen_fd = socket(AF_UNIX, SOCK_STREAM | SOCK_CLOEXEC, 0);
  if (listen_fd < 0) {
    perror("opencode-wayland-context: socket");
    wl_display_disconnect(display);
    return 2;
  }

  unlink(socket_path);
  if (bind(listen_fd, (struct sockaddr *)&address, sizeof(address)) < 0 || listen(listen_fd, 1) < 0) {
    perror("opencode-wayland-context: bind");
    close(listen_fd);
    wl_display_disconnect(display);
    return 2;
  }

  int close_pipe[2];
  if (pipe2(close_pipe, O_CLOEXEC) < 0) {
    perror("opencode-wayland-context: pipe2");
    close(listen_fd);
    unlink(socket_path);
    wl_display_disconnect(display);
    return 2;
  }

  struct wp_security_context_v1 *context =
      wp_security_context_manager_v1_create_listener(state.manager, listen_fd, close_pipe[0]);
  wp_security_context_v1_set_sandbox_engine(context, engine);
  wp_security_context_v1_set_app_id(context, app_id);
  const char *instance = strrchr(socket_path, '/');
  wp_security_context_v1_set_instance_id(context, instance == NULL ? socket_path : instance + 1);
  wp_security_context_v1_commit(context);
  close(listen_fd);
  close(close_pipe[0]);

  if (wl_display_roundtrip(display) < 0) {
    fprintf(stderr, "opencode-wayland-context: security context commit failed\n");
    close(close_pipe[1]);
    unlink(socket_path);
    wl_display_disconnect(display);
    return 2;
  }
  wl_display_disconnect(display);

  const pid_t child = fork();
  if (child < 0) {
    perror("opencode-wayland-context: fork");
    close(close_pipe[1]);
    unlink(socket_path);
    return 2;
  }
  if (child == 0) {
    close(close_pipe[1]);
    execvp(command[0], command);
    perror("opencode-wayland-context: exec");
    _exit(127);
  }

  int status = 0;
  while (waitpid(child, &status, 0) < 0) {
    if (errno != EINTR) {
      perror("opencode-wayland-context: waitpid");
      close(close_pipe[1]);
      unlink(socket_path);
      return 2;
    }
  }
  close(close_pipe[1]);
  unlink(socket_path);

  if (WIFEXITED(status)) {
    return WEXITSTATUS(status);
  }
  if (WIFSIGNALED(status)) {
    return 128 + WTERMSIG(status);
  }
  return 2;
}
