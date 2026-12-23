{ pkgs, ... }:
let
  herdrIntegration = "${pkgs.herdr}/share/herdr/integrations/opencode";
in
{
  programs.opencode = {
    enable = true;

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
  };

  xdg.configFile = {
    "opencode/herdr-opencode/tui.js" = {
      source = "${herdrIntegration}/tui.js";
      force = true;
    };
    "opencode/herdr-tui-session.js" = {
      source = "${herdrIntegration}/herdr-tui-session.js";
      force = true;
    };
    "opencode/plugins/herdr-agent-state.js" = {
      source = "${herdrIntegration}/herdr-agent-state.js";
      force = true;
    };
    "opencode/tui.jsonc" = {
      text = ''
        {
          "plugin": ["./herdr-tui-session.js"]
        }
      '';
      force = true;
    };
  };
}
