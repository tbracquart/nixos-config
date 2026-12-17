{ config, lib, pkgs, ... }:

let
  cfg = config.my.boot.limine;
in
{
  options.my.boot.limine.enable = lib.mkEnableOption
    "le démarrage Limine silencieux avec Plymouth";

  config = lib.mkIf cfg.enable {
    boot = {
      loader = {
        # Une seconde pour choisir une génération, sur les deux machines.
        timeout = 1;

        limine = {
          enable = true;
          maxGenerations = 20;

          # Sans souris, Limine affiche les entrées immédiatement
          # au lieu d'attendre environ deux secondes.
          extraConfig = ''
            mouse: no
          '';

          style = {
            wallpapers = [
              (pkgs.fetchurl {
                name = "nix-wallpaper.png";
                url = "https://wallpaperaccess.com/full/23970580.jpg";
                hash = "sha256-5DcL/eP6BYg8NIhVDxrgRiyt4EYd5dg6bBShzpYqUWE=";
              })
            ];
            wallpaperStyle = "stretched";
          };
        };
      };

      # Dernier noyau Linux officiel.
      kernelPackages = pkgs.linuxPackages_latest;

      # Démarrage silencieux : garder l’animation Plymouth à l’écran
      # et éviter les logs avant/après, sauf erreurs importantes.
      consoleLogLevel = 3;
      kernelParams = [
        "quiet"
        "splash"
        "loglevel=3"
        "systemd.show_status=auto"
        "rd.systemd.show_status=auto"
        "rd.udev.log_level=3"
        "udev.log_priority=3"
      ];

      plymouth = {
        enable = true;
        theme = "bgrt";
      };
    };
  };
}
