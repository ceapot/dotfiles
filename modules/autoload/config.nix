{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  options = {
    username = mkOption { type = types.str; };
    git_username = mkOption { type = types.str; };
    git_usermail = mkOption { type = types.str; };
    home_path = mkOption { type = types.str; };
    font = mkOption { type = types.str; };
    icon_theme = mkOption { type = types.str; };
    pictures = mkOption { type = types.str; };
    screenshots = mkOption { type = types.str; };
    scheme = mkOption { type = types.path; };
  };

  config = {
    username = "ceapot";
    git_username = "ceapot";
    git_usermail = "me@ceapot.com";

    home_path = lib.mkDefault "/home/${config.username}";
    font = "JetBrainsMono Nerd Font";
    icon_theme = "Colloid-Dark";
    pictures = "${config.home_path}/Pictures";
    screenshots = "${config.pictures}/Screenshots";
    scheme = "${pkgs.base16-schemes}/share/themes/caroline.yaml";
  };
}
