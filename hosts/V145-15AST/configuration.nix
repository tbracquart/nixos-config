{ ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ./users.nix
    ../../common
  ];

  networking.hostName = "V145-15AST";
  system.stateVersion = "26.05";

  my.profile = "laptop";

  # La base Home Manager de Thibaut vient de common/ ; ici, seulement
  # la configuration de Quentin, propre à cette machine.
  home-manager.users.quentin.imports = [
    ../../users/quentin/base.nix
  ];

  my.authentication.howdy.enable = true;
  my.desktop.plasma.enable = true;
  my.flatpak.enable = true;
  my.graphics.amd.enable = true;

  # Le profil laptop définit 80 % par défaut, mais cette machine ne doit pas
  # appliquer de limite de charge en raison de l'état de sa batterie.
  my.power.batteryChargeLimit = null;
}
