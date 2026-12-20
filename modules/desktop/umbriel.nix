{ config, inputs, lib, ... }:

let
  cfg = config.my.desktop.umbriel;
in
{
  imports = [ inputs.umbriel.nixosModules.default ];

  options.my.desktop.umbriel.enable = lib.mkEnableOption
    "le compositeur Wayland Umbriel";

  config = lib.mkIf cfg.enable {
    # Le module Umbriel installe le compositeur, enregistre sa session
    # auprès du gestionnaire d'affichage, active le support graphique
    # et configure xdg-desktop-portal-umbriel pour le partage d'écran.
    # Les configurations Umbriel et Noctalia restent des fichiers TOML
    # versionnés dans le dépôt et liés par Home Manager.
    programs.umbriel.enable = true;

    # Noctalia vit dans son module commun, activé ici : Umbriel est
    # le seul compositeur, Noctalia ne dépend que de lui.
    my.desktop.noctalia.enable = true;
  };
}
