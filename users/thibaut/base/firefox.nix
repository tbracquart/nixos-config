{
  programs.firefox = {
    enable = true;
    languagePacks = [ "fr" ];

    policies = {
      Preferences = {
        "browser.taskbarTabs.enabled" = {
          Value = true;
          Status = "locked";
        };

        # Interface Firefox en français dès la création du profil.
        "intl.locale.requested" = {
          Value = "fr";
          Status = "default";
        };

        # Langues préférées annoncées aux sites web.
        "intl.accept_languages" = {
          Value = "fr-FR, fr, en-US, en";
          Status = "default";
        };
      };

      ExtensionSettings."78272b6fa58f4a1abaac99321d503a20@proton.me" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
      };
    };
  };
}
