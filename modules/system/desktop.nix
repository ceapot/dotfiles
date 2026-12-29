{ config, pkgs, ... }:
let
  session = {
    user = config.username;
    command = "${pkgs.coreutils}/bin/env XDG_SESSION_TYPE=wayland ${config.programs.umbriel.package}/bin/start-umbriel";
  };
in
{
  programs = {
    umbriel.enable = true;
    noctalia = {
      enable = true;
      recommendedServices.enable = true;
    };
  };

  services.gvfs.enable = true;

  services.greetd = {
    enable = true;
    settings = {
      default_session = session;
      initial_session = session;
    };
  };
}
