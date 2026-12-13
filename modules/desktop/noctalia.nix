{ config, lib, ... }:

let
  cfg = config.my.desktop.noctalia;
in
{
  options.my.desktop.noctalia.enable = lib.mkEnableOption
    "le shell Noctalia et son greeter";

  # Module commun à Hyprland et Umbriel : chaque compositeur l'active,
  # donc chacun fonctionne sans l'autre, et les réglages Noctalia
  # n'existent qu'à un seul endroit.
  config = lib.mkIf cfg.enable {
    services.libinput.enable = true;

    programs.noctalia = {
      enable = true;
      systemd.enable = true;
      recommendedServices.enable = true;
    };

    services.displayManager.noctalia-greeter = {
      enable = true;
      settings = {
        output.scale = 1;
        keyboard.layout = "fr";
        auth.allow_empty_password = true;
      };
    };
  };
}
