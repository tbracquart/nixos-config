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

        # Démarrage UEFI et BIOS Legacy.
        efiSupport = true;
        efiInstallAsRemovable = true;

        biosSupport = true;
        biosDevice =
          "/dev/disk/by-id/usb-SSK_SSD_Portable_SSD_SSKPSSD0000000000245-0:0";
        partitionIndex = 1;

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

      # Ne jamais modifier la mémoire UEFI de l'ordinateur hôte.
      efi.canTouchEfiVariables = false;

      timeout = 3;
    };

    # Dernier noyau Linux officiel, comme sur le ZenBook.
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
}
