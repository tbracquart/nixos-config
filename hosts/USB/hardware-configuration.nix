{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Pilotes nécessaires au démarrage depuis un SSD USB.
  boot.initrd.availableKernelModules = [
    # Contrôleurs USB 2.0 et 3.x.
    "ehci_pci"
    "xhci_pci"

    # Clavier USB dans l'initrd.
    "usbhid"

    # Stockage USB.
    "uas"
    "usb_storage"
    "sd_mod"
  ];

  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  # Volume système chiffré avec LUKS2.
  boot.initrd.luks.devices."cryptroot".device =
    "/dev/disk/by-uuid/00544b1f-d0ef-455d-a80f-320fded0ba51";

  fileSystems."/" = {
    device = "/dev/mapper/cryptroot";
    fsType = "ext4";
  };

  # Partition EFI non chiffrée.
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/2109-7866";
    fsType = "vfat";
    options = [ "fmask=0022" "dmask=0022" ];
  };

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
