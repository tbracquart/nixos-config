{ pkgs, inputs, ... }:

{
  home.stateVersion = "26.05";

  programs.firefox = {
    enable = true;
    languagePacks = [ "fr" ];

    policies.Preferences = {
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
  };

  # Conserver pour Quentin les paquets auparavant installés globalement.
  home.packages = (with pkgs; [
    cachix
    celluloid
    fastfetch
    libreoffice
    peazip
    ripgrep
    tree
    udiskie
  ]) ++ [
    inputs.multiverse.packages.${pkgs.stdenv.hostPlatform.system}.mvs
  ];
}
