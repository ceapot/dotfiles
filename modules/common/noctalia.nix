{ config, ... }:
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
          "clock@DP-3" = {
            type = "clock";
            output = "DP-3";
            cx = 1280.0;
            cy = 653.0;
            box_width = 480.0;
            box_height = 160.0;
            settings = {
              format = "{:%-I:%M}";
              background = false;
            };
          };
          "clock@eDP-1" = {
            type = "clock";
            output = "eDP-1";
            cx = 960.0;
            cy = 473.0;
            box_width = 480.0;
            box_height = 160.0;
            settings = {
              format = "{:%-I:%M}";
              background = false;
            };
          };
          "clock@HDMI-A-2" = {
            type = "clock";
            output = "HDMI-A-2";
            cx = 960.0;
            cy = 473.0;
            box_width = 480.0;
            box_height = 160.0;
            settings = {
              format = "{:%-I:%M}";
              background = false;
            };
          };
          "lockscreen-login-box@DP-3" = {
            type = "login_box";
            output = "DP-3";
            cx = 1280.0;
            cy = 780.0;
            settings = {
              layout = "compact";
              show_unlock_hint = false;
              background_opacity = 0.0;
            };
          };
          "lockscreen-login-box@eDP-1" = {
            type = "login_box";
            output = "eDP-1";
            cx = 960.0;
            cy = 600.0;
            settings = {
              layout = "compact";
              show_unlock_hint = false;
              background_opacity = 0.0;
            };
          };
          "lockscreen-login-box@HDMI-A-2" = {
            type = "login_box";
            output = "HDMI-A-2";
            cx = 960.0;
            cy = 600.0;
            settings = {
              layout = "compact";
              show_unlock_hint = false;
              background_opacity = 0.0;
            };
          };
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
