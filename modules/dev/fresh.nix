_: {
  programs.fresh-editor = {
    enable = true;
    mutableSettings = true;

    settings = {
      version = 1;
      theme = "terminal";

      file_explorer = {
        follow_active_buffer = true;
        width = "28%";
      };

      plugins.git_explorer.settings.color_names = true;
    };
  };
}
