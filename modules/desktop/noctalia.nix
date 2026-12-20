{ config, lib, ... }:

let
  cfg = config.my.desktop.noctalia;
in
{
  options.my.desktop.noctalia.enable = lib.mkEnableOption
    "le shell Noctalia et son greeter";

  # Module Noctalia séparé, activé par Umbriel : les réglages du
  # shell n'existent qu'à un seul endroit.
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
