{ lib, pkgs, ... }:
let
  askRule = action: {
    inherit action;
    resource = "*";
    effect = "ask";
  };

  askVaultWrites = map askRule [
    "agentgateway_silverbullet_create-note"
    "agentgateway_silverbullet_edit-note"
    "agentgateway_silverbullet_delete-note"
  ];

  denyRule = action: resource: {
    inherit action resource;
    effect = "deny";
  };

  secretPaths = [
    "$HOME/.ssh/*"
    "$HOME/.kube/*"
    "$HOME/.talos/*"
    "$HOME/.config/sops/*"
    "$HOME/.gnupg/*"
    "$HOME/.config/opencode/agentgateway-auth"
    "$HOME/.config/opencode/agentgateway-auth*"
  ];

  secretReadDenies = map (denyRule "read") secretPaths;

  secretEditDenies = map (denyRule "edit") secretPaths;

  permissions = askVaultWrites ++ secretReadDenies ++ secretEditDenies;

  deniedShell = [
    "sudo *"
    "rm -rf /"
    "rm -rf /*"
    "git push *--force*"
    "git push -f*"
    "git push --force*"
    "git reset --hard*"
    "gh pr merge"
    "gh pr merge *"
    "kubectl create *"
    "kubectl apply *"
    "kubectl delete *"
    "kubectl edit *"
    "kubectl patch *"
    "kubectl scale *"
    "kubectl replace *"
    "kubectl drain *"
    "kubectl cordon *"
    "kubectl uncordon *"
    "kubectl rollout restart *"
    "kubectl annotate *"
    "kubectl label *"
    "helm install *"
    "helm upgrade *"
    "helm uninstall *"
    "helm rollback *"
    "flux delete *"
    "flux suspend *"
    "flux resume *"
    "flux bootstrap *"
    "talosctl reset *"
    "talosctl upgrade *"
    "talosctl apply-config *"
    "talosctl bootstrap *"
    "talosctl etcd *"
  ];

  deniedReads = [
    "read:*/.ssh/*"
    "read:*/.kube/*"
  ];

  policyRule = resource: {
    action = "tool.use";
    inherit resource;
    effect = "deny";
  };

  shellPolicy = command: policyRule ("shell:" + command);

  shellPolicies = map shellPolicy deniedShell;

  readPolicies = map policyRule deniedReads;

  policies = shellPolicies ++ readPolicies;

  opencode = lib.getExe pkgs.opencode;

  bwrap = lib.getExe pkgs.bubblewrap;

  waylandContext = pkgs.stdenv.mkDerivation {
    pname = "opencode-wayland-context";
    version = "1";
    src = ./opencode-wayland-context.c;
    dontUnpack = true;
    nativeBuildInputs = [
      pkgs.pkg-config
      pkgs.wayland-scanner
    ];
    buildInputs = [ pkgs.wayland ];
    buildPhase = ''
      runHook preBuild
      wayland-scanner client-header ${pkgs.wayland-protocols}/share/wayland-protocols/staging/security-context/security-context-v1.xml security-context-v1-client-protocol.h
      wayland-scanner private-code ${pkgs.wayland-protocols}/share/wayland-protocols/staging/security-context/security-context-v1.xml security-context-v1-protocol.c
      $CC -O2 -Wall -I. -o opencode-wayland-context $src security-context-v1-protocol.c $(pkg-config --cflags --libs wayland-client)
      runHook postBuild
    '';
    installPhase = ''
      runHook preInstall
      install -Dm755 opencode-wayland-context $out/bin/opencode-wayland-context
      runHook postInstall
    '';
  };

  opencodeSandbox = pkgs.writeShellScriptBin "opencode" ''
    set -eu

    if [ "''${OPENCODE_SANDBOX:-0}" = 1 ]; then
      exec ${opencode} "$@"
    fi

    repo="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
    if [ "$repo" = "$HOME" ] || [ "$repo" = / ]; then
      echo "opencode sandbox: run inside a repository" >&2
      exit 1
    fi

    mkdir -p "$HOME/.local/share/opencode" "$HOME/.local/state/opencode" "$HOME/.cache/opencode" "$HOME/.cache/nix" "$HOME/.hindsight"

    wayland_context=
    if [ -n "''${XDG_RUNTIME_DIR:-}" ] && [ -n "''${WAYLAND_DISPLAY:-}" ] && [ -S "$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY" ]; then
      wayland_context="$XDG_RUNTIME_DIR/opencode-wayland-$$.sock"
    fi

    args=(
      --unshare-all
      --share-net
      --die-with-parent
      --ro-bind / /
      --dev /dev
      --proc /proc
      --tmpfs /tmp
      --tmpfs /run/user
      --tmpfs "$HOME"
      --dir /tmp/xdg-runtime
      --bind "$repo" "$repo"
      --bind "$HOME/.local/share/opencode" "$HOME/.local/share/opencode"
      --bind "$HOME/.local/state/opencode" "$HOME/.local/state/opencode"
      --bind "$HOME/.cache/opencode" "$HOME/.cache/opencode"
      --bind "$HOME/.cache/nix" "$HOME/.cache/nix"
      --bind "$HOME/.hindsight" "$HOME/.hindsight"
      --ro-bind-try "$HOME/.config/opencode" "$HOME/.config/opencode"
      --ro-bind-try "$HOME/.config/git" "$HOME/.config/git"
      --ro-bind-try "$HOME/.gitconfig" "$HOME/.gitconfig"
      --ro-bind-try "$HOME/.config/nix" "$HOME/.config/nix"
      --ro-bind-try "$HOME/.agents" "$HOME/.agents"
      --ro-bind-try "$HOME/.ssh/config" "$HOME/.ssh/config"
      --ro-bind-try "$HOME/.ssh/known_hosts" "$HOME/.ssh/known_hosts"
      --bind-try /nix/var/nix/daemon-socket /nix/var/nix/daemon-socket
      --setenv HOME "$HOME"
      --setenv XDG_CONFIG_HOME "$HOME/.config"
      --setenv XDG_DATA_HOME "$HOME/.local/share"
      --setenv XDG_STATE_HOME "$HOME/.local/state"
      --setenv XDG_CACHE_HOME "$HOME/.cache"
      --setenv XDG_RUNTIME_DIR /tmp/xdg-runtime
      --setenv OPENCODE_SANDBOX 1
      --setenv TERM "''${TERM:-xterm-256color}"
      --chdir "$repo"
    )

    for key in "$HOME"/.ssh/*.pub; do
      if [ -e "$key" ]; then
        args+=(--ro-bind "$key" "$key")
      fi
    done

    if [ -S "''${SSH_AUTH_SOCK:-}" ]; then
      args+=(--bind "$SSH_AUTH_SOCK" "$SSH_AUTH_SOCK")
    fi

    if [ -n "$wayland_context" ]; then
      args+=(--bind "$wayland_context" /tmp/xdg-runtime/wayland-0 --setenv WAYLAND_DISPLAY wayland-0)
      exec ${waylandContext}/bin/opencode-wayland-context "$wayland_context" ceapot-bwrap opencode -- ${bwrap} "''${args[@]}" ${opencode} --standalone "$@"
    fi

    exec ${bwrap} "''${args[@]}" ${opencode} --standalone "$@"
  '';

  sandboxedOpencode = pkgs.symlinkJoin {
    name = "opencode-sandboxed-${pkgs.opencode.version}";
    paths = [ opencodeSandbox ];
    inherit (pkgs.opencode) version;
    meta = pkgs.opencode.meta // {
      mainProgram = "opencode";
    };
    passthru = pkgs.opencode.passthru or { };
  };

  opencodeRaw = pkgs.writeShellScriptBin "opencode-raw" ''
    exec ${opencode} "$@"
  '';
in
{
  programs.opencode = {
    enable = true;
    package = sandboxedOpencode;

    extraPackages = [ pkgs.nodejs ];

    cli = {
      theme = {
        name = "system";
        mode = "dark";
      };
      animations = true;
      plugins = [ "./herdr-opencode" ];
      session = {
        sidebar = "hide";
        thinking = "show";
        new_location = "launch";
        permissions = "prompt";
      };
    };

    settings = {
      mcp.servers.agentgateway = {
        type = "remote";
        url = "https://mcp.internal.reli.cc/mcp";
        oauth = false;
        headers.Authorization = "{file:~/.config/opencode/agentgateway-auth}";
      };
      plugins = [
        "@dietrichgebert/ponytail"
        "@vectorize-io/hindsight-coding-agents"
      ];
      inherit permissions policies;
    };
  };

  home.file.".hindsight/coding-agent.json".text = builtins.toJSON {
    apiUrl = "https://hindsight.internal.reli.cc";
    bankId = "bank";
    dynamicBankId = false;
    autoUpdate = false;
  };

  home.packages = [ opencodeRaw ];
}
