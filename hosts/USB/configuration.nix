{ config, inputs, myConfig, pkgs, ... }:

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

  my.boot.limine.enable = true;
  my.compatibility.nix-ld.enable = true;
  my.desktop.hyprland.enable = true;
  my.desktop.umbriel.enable = true;
  my.networking.iwlwifi.stabilize.enable = true;

  # Autologin Umbriel uniquement sur l'USB : LUKS demande déjà la
  # passphrase au démarrage. greetd lance donc directement la session
  # Umbriel au premier boot ; après une déconnexion, le greeter Noctalia
  # réapparaît normalement.
  services.greetd.settings.initial_session = {
    command = "${config.programs.umbriel.package}/bin/start-umbriel";
    user = myConfig.username;
  };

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
