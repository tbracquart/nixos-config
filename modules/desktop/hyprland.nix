{ config, lib, ... }:

let
  cfg = config.my.desktop.hyprland;
in
{
  options.my.desktop.hyprland.enable = lib.mkEnableOption
    "le gestionnaire de fenêtres Hyprland";

  config = lib.mkIf cfg.enable {
    programs.hyprland.enable = true;

    # Noctalia vit dans son module commun, activé ici comme dans Umbriel.
    my.desktop.noctalia.enable = true;
  };
}
