{
  config,
  inputs,
  ...
}:
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;

    profiles.default = {
      keyboardShortcuts = [
        {
          id = "zen-toggle-sidebar";
          key = "b";
          modifiers.control = true;
        }
        {
          id = "viewBookmarksSidebarKb";
          disabled = true;
        }
        {
          id = "key_selectTab1";
          key = "1";
          modifiers.control = true;
        }
        {
          id = "key_selectTab2";
          key = "2";
          modifiers.control = true;
        }
        {
          id = "key_selectTab3";
          key = "3";
          modifiers.control = true;
        }
        {
          id = "key_selectTab4";
          key = "4";
          modifiers.control = true;
        }
        {
          id = "key_selectTab5";
          key = "5";
          modifiers.control = true;
        }
        {
          id = "key_selectTab6";
          key = "6";
          modifiers.control = true;
        }
        {
          id = "key_selectTab7";
          key = "7";
          modifiers.control = true;
        }
        {
          id = "key_selectTab8";
          key = "8";
          modifiers.control = true;
        }
        {
          id = "key_selectLastTab";
          key = "9";
          modifiers.control = true;
        }
      ];

      settings = {
        "ui.key.menuAccessKeyFocuses" = false;
        "signon.rememberSignons" = false;
        "signon.autofillForms" = false;
        "signon.generation.enabled" = false;
        "browser.startup.page" = 1;
        "browser.startup.homepage" = "https://ceapot.github.io/homepage/";
        "browser.translations.automaticallyPopup" = false;
        "browser.translations.enable" = false;
        "media.videocontrols.picture-in-picture.enabled" = false;
        "zen.theme.accent-color" = config.lib.stylix.colors.withHashtag.base0D;
      };
    };
  };
}
