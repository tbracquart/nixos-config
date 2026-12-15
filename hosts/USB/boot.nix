{ pkgs, ... }:

{
  boot = {
    loader = {
      limine = {
        enable = true;
        maxGenerations = 20;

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

    plymouth = {
      enable = true;
      theme = "bgrt";
    };
  };
}
