{ inputs, myConfig, pkgs, ... }:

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

  my.compatibility.nix-ld.enable = true;
  my.desktop.hyprland.enable = true;
  my.desktop.umbriel.enable = true;
  my.virtualisation.libvirt.enable = true;
  my.virtualisation.libvirt.user = myConfig.username;

  # Firmwares redistribuables pour démarrer sur des machines variées.
  hardware.enableRedistributableFirmware = true;

  # Graphiques portables Intel, AMD et NVIDIA libre via Mesa.
  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      # Intel : accélération vidéo matérielle.
      intel-media-driver
      vpl-gpu-rt

      # AMD et générique : VA-API et pont VDPAU.
      libva
      libvdpau-va-gl
    ];

    extraPackages32 = with pkgs.pkgsi686Linux; [
      libva
    ];
  };
}
