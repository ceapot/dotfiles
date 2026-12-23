{ config, ... }:
let
  colors = config.lib.stylix.colors.withHashtag;
in
{
  programs.fastfetch = {
    enable = true;

    settings = {
      "$schema" = "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json";

      logo = "nixos-linux";

      display = {
        color = {
          keys = colors.base0B;
          title = colors.base0D;
        };
        percent.type = 9;
        separator = " 󰁔 ";
      };

      modules = [
        {
          type = "custom";
          outputColor = colors.base0D;
          format = "┌──────────── OS Information ────────────┐";
        }
        {
          type = "title";
          key = " ╭─ ";
          keyColor = colors.base0B;
          color = {
            user = colors.base0B;
            host = colors.base0B;
          };
        }
        {
          type = "os";
          key = " ├─ ";
          keyColor = colors.base0B;
        }
        {
          type = "kernel";
          key = " ├─ ";
          keyColor = colors.base0B;
        }
        {
          type = "packages";
          key = " ├─ ";
          keyColor = colors.base0B;
        }
        {
          type = "font";
          key = " ├─ 󰌵";
          keyColor = colors.base0B;
        }
        {
          type = "shell";
          key = " ╰─  ";
          keyColor = colors.base0B;
        }
        {
          type = "custom";
          outputColor = colors.base0D;
          format = "├───────── Hardware Information ─────────┤";
        }
        {
          type = "display";
          key = " ╭─ 󰍹 ";
          keyColor = colors.base0D;
          compactType = "original-with-refresh-rate";
        }
        {
          type = "cpu";
          key = " ├─ 󰍛 ";
          keyColor = colors.base0D;
        }
        {
          type = "gpu";
          key = " ├─  ";
          keyColor = colors.base0D;
        }
        {
          type = "disk";
          key = " ├─ 󱛟 ";
          keyColor = colors.base0D;
        }
        {
          type = "memory";
          key = " ╰─  ";
          keyColor = colors.base0D;
        }
        {
          type = "custom";
          outputColor = colors.base0D;
          format = "├───────── Software Information ─────────┤";
        }
        {
          type = "wm";
          key = " ╭─  ";
          keyColor = colors.base0A;
        }
        {
          type = "terminal";
          key = " ╰─  ";
          keyColor = colors.base0A;
        }
        {
          type = "custom";
          outputColor = colors.base0D;
          format = "└────────────────────────────────────────┘";
        }
        {
          type = "custom";
          format = "   {#39}   {#34}    {#36}    {#35}    {#34}    {#33}    {#32}    {#31} ";
        }
        "break"
      ];
    };
  };
}
