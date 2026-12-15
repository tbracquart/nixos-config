{ inputs, myConfig, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./boot.nix
    ../../common
  ];

  networking.hostName = "USB";

  system.stateVersion = "26.05";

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
