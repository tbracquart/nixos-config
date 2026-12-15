{ pkgs, ... }:

{
  boot = {
    loader = {
      limine = {
        enable = true;
        maxGenerations = 20;

        # Sans souris, Limine affiche les entrées immédiatement
        # au lieu d'attendre environ deux secondes sur le ZenBook.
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
      efi.canTouchEfiVariables = true;
      timeout = 1;
    };

    kernelPackages = pkgs.linuxPackages_latest;
    # Démarrage silencieux : garder l’animation Plymouth à l’écran
    # et éviter les logs avant/après, sauf erreurs importantes.
    consoleLogLevel = 3;
    kernelParams = [
      "i915.force_probe=!9a49"
      "xe.force_probe=9a49"
      "quiet"
      "splash"
      "loglevel=3"
      "systemd.show_status=auto"
      "rd.systemd.show_status=auto"
      "rd.udev.log_level=3"
      "udev.log_priority=3"
    ];

    resumeDevice = "/dev/mapper/luks-a0f369c9-319a-4e22-ac5f-7b5a191b22e8";

    plymouth = {
      enable = true;
      theme = "bgrt";
    };

    initrd = {
      kernelModules = [ "xe" ];
      luks.devices."luks-a0f369c9-319a-4e22-ac5f-7b5a191b22e8".device =
        "/dev/disk/by-uuid/a0f369c9-319a-4e22-ac5f-7b5a191b22e8";
    };
  };
}
