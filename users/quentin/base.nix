{ pkgs, inputs, ... }:

{
  home.stateVersion = "26.05";

  programs.firefox = {
    enable = true;
    languagePacks = [ "fr" ];

    policies.Preferences."browser.taskbarTabs.enabled" = {
      Value = true;
      Status = "locked";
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
