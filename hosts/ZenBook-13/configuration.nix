{ myConfig, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ./numberpad.nix
    ../../common
    ../../users/thibaut/storage.nix
  ];

  networking.hostName = "ZenBook-13";
  system.stateVersion = "26.05";

  # Garde de la marge pour le bureau pendant les mises à jour :
  # 3 builds en parallèle, 2 cœurs logiques chacun, et
  # 8 substitutions de cache simultanées au lieu de 16.
  nix.settings = {
    max-jobs = 3;
    cores = 2;
    max-substitution-jobs = 8;
  };

  home-manager.users.${myConfig.username}.imports = [
    ../../users/thibaut/base
    ../../users/thibaut/variants/zenbook.nix
  ];

  my.profile = "laptop";
  my.authentication.howdy.ir.enable = true;
  my.boot.limine.enable = true;
  my.compatibility.nix-ld.enable = true;
  my.desktop.umbriel.enable = true;
  my.graphics.intel.enable = true;
  my.location.geoclue2.enable = true;
  my.networking.iwlwifi.stabilize.enable = true;
  my.virtualisation.libvirt.enable = true;
  my.virtualisation.libvirt.user = myConfig.username;
}
