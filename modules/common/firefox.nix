{
  pkgs,
  ...
}:
{
  programs.firefox = {
    enable = true;
    package = pkgs.firefox;
    configPath = ".mozilla/firefox";

    profiles.default = {
      settings = import ./browser-prefs.nix;
    };
  };
}
