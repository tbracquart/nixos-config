{ config, inputs, lib, ... }:

let
  cfg = config.my.desktop.umbriel;
in
{
  imports = [ inputs.umbriel.nixosModules.default ];

  options.my.desktop.umbriel.enable = lib.mkEnableOption
    "le compositeur Wayland Umbriel";

  config = lib.mkIf cfg.enable {
    services.libinput.enable = true;

    # Le module Umbriel installe le compositeur, enregistre sa session
    # auprès du gestionnaire d'affichage, active le support graphique
    # et configure xdg-desktop-portal-umbriel pour le partage d'écran.
    # Hyprland reste activé : Umbriel est un choix de session en plus,
    # pas un remplacement, tant que le test n'est pas concluant.
    #
    # Pas de configuration déclarative ici : la configuration Umbriel
    # reste un fichier TOML dans le dépôt, comme Noctalia
    # (users/thibaut/dotfiles/noctalia-settings.toml). Pour ce premier
    # test, aucun fichier n'est ajouté : sans
    # ~/.config/umbriel/config.toml, Umbriel charge sa configuration
    # empaquetée, et Noctalia démarre via son service systemd existant.
    programs.umbriel.enable = true;
  };
}
