{ pkgs, ... }:
{
  programs.fresh-editor = {
    enable = true;
    mutableSettings = true;
    package = pkgs.fresh-editor.overrideAttrs (_: {
      doCheck = false;
    });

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
