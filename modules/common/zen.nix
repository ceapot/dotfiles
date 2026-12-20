{
  inputs,
  ...
}:
{
  imports = [ inputs.zen-browser.homeModules.beta ];

  programs.zen-browser = {
    enable = true;

    profiles.default = {
      settings = {
        "ui.key.menuAccessKeyFocuses" = false;
        "signon.rememberSignons" = false;
        "signon.autofillForms" = false;
        "signon.generation.enabled" = false;
        "browser.formfill.enable" = false;
        "browser.toolbars.bookmarks.visibility" = "never";
        "browser.startup.homepage" = "https://ceapot.github.io/homepage/";
        "browser.translations.automaticallyPopup" = false;
        "browser.translations.enable" = false;
        "media.videocontrols.picture-in-picture.enabled" = false;
      };
    };
  };
}
