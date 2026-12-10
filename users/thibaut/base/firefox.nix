{
  programs.firefox = {
    enable = true;
    languagePacks = [ "fr" ];

    policies = {
      Preferences."browser.taskbarTabs.enabled" = {
        Value = true;
        Status = "locked";
      };

      ExtensionSettings."78272b6fa58f4a1abaac99321d503a20@proton.me" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/proton-pass/latest.xpi";
      };
    };
  };
}
