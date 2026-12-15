{ ... }:

{
  boot.loader = {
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
    };

    # Ne jamais modifier la mémoire UEFI de l'ordinateur hôte.
    efi.canTouchEfiVariables = false;

    timeout = 3;
  };
}
