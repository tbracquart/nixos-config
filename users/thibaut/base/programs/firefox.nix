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

        # Thème Purple starfield - Animated activé par défaut.
        "extensions.activeThemeID" = {
          Value = "{5adf2485-4acd-42a8-b04c-1b0a6b03ddd0}";
          Status = "default";
        };

        # Correction orthographique en français par défaut.
        "spellchecker.dictionary" = {
          Value = "fr-FR";
          Status = "default";
        };
      };

      ExtensionSettings = {
        "78272b6fa58f4a1abaac99321d503a20@proton.me" = {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
        };

        # Thème Purple starfield - Animated.
        "{5adf2485-4acd-42a8-b04c-1b0a6b03ddd0}" = {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/purple-starfield-animated/latest.xpi";
        };

        # Dictionnaire français pour la correction orthographique.
        "fr-dicollecte@dictionaries.addons.mozilla.org" = {
          installation_mode = "normal_installed";
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/dictionnaire-fran%C3%A7ais1/latest.xpi";
        };
      };
    };
  };
}
