{ inputs, myConfig, lib, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ../../common
  ];

  networking.hostName = "USB";

  system.stateVersion = "26.05";

  # Identité Age propre au système USB.
  sops.age = {
    keyFile = "/var/lib/sops-nix/age-key.txt";

    # Ne pas utiliser la clé SSH du ZenBook.
    sshKeyPaths = lib.mkForce [ ];
  };

  # Ne pas utiliser de clé SSH pour le déchiffrement GnuPG.
  sops.gnupg.sshKeyPaths = lib.mkForce [ ];

  # Configuration Home Manager.
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    extraSpecialArgs = { inherit inputs myConfig; };

    users.${myConfig.username} = {
      imports = [
        ../../users/thibaut/base
        ../../users/thibaut/variants/zenbook.nix
      ];
    };  
  };

  my.desktop.hyprland.enable = true;
  my.desktop.umbriel.enable = true;

  # Accélération graphique générique avec Mesa.
  hardware.graphics.enable = true;
}
