{ config, ... }:
let
  mkClock = output: cx: cy: {
    type = "clock";
    inherit output cx cy;
    box_width = 480.0;
    box_height = 160.0;
    settings = {
      format = "{:%-I:%M}";
      background = false;
    };
  };

  mkLoginBox = output: cx: cy: {
    type = "login_box";
    inherit output cx cy;
    settings = {
      layout = "compact";
      show_unlock_hint = false;
      background_opacity = 0.0;
    };
  };
in
{
  programs.noctalia = {
    enable = true;
    settings = {
      bar = {
        order = [ "default" ];
        default = {
          position = "top";
          margin_ends = 0;
          radius = 0;
          thickness = 35;
          scale = 1.05;
          widget_spacing = 10;
          start = [ "workspaces" ];
          center = [ "clock" ];
          end = [
            "tray"
            "notifications"
            "volume"
            "battery"
            "session"
          ];
        };
      };

      widget = {
        workspaces = {
          show_labels = false;
          hide_when_empty = true;
          pill_scale = 0.875;
        };
        network.show_label = false;
        volume.show_label = false;
        battery.show_label = false;
        clock.format = "{:%b %d  %-I:%M %p}";
      };

      location.auto_locate = true;

      weather = {
        enabled = true;
        unit = "metric";
      };

      lockscreen_widgets = {
        enabled = true;
        schema_version = 2;
        widget_order = [
          "clock@DP-3"
          "clock@eDP-1"
          "clock@HDMI-A-2"
          "lockscreen-login-box@DP-3"
          "lockscreen-login-box@eDP-1"
          "lockscreen-login-box@HDMI-A-2"
        ];
        widget = {
          "clock@DP-3" = mkClock "DP-3" 1280.0 653.0;
          "clock@eDP-1" = mkClock "eDP-1" 960.0 473.0;
          "clock@HDMI-A-2" = mkClock "HDMI-A-2" 960.0 473.0;
          "lockscreen-login-box@DP-3" = mkLoginBox "DP-3" 1280.0 780.0;
          "lockscreen-login-box@eDP-1" = mkLoginBox "eDP-1" 960.0 600.0;
          "lockscreen-login-box@HDMI-A-2" = mkLoginBox "HDMI-A-2" 960.0 600.0;
        };
      };

      shell = {
        font_family = config.font;
        screenshot.directory = config.screenshots;
      };

      wallpaper = {
        enabled = true;
        directory = "${config.pictures}/Wallpapers";
      };

      lockscreen.transition = [ "fade" ];

      idle.behavior = {
        lock = {
          timeout = 900;
          action = "lock";
        };
        suspend = {
          timeout = 1800;
          action = "lock_and_suspend";
        };
      };
    };
  };
}
