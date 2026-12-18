{
  description = "NixOS + Home Manager Flake pour ZenBook 13, V145-15AST et USB";

  nixConfig = {
    # Nix exige des valeurs littérales dans nixConfig : impossible d'importer
    # caches.nix ou config.nix ici. Garder cette liste synchronisée avec
    # common/system/caches.nix.
    extra-substituters = [
      "https://nix-community.cachix.org"
      # "https://attic.xuyh0120.win/lantian"
      "https://freesmlauncher.cachix.org"
      "https://noctalia.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      # "lantian:EeAUQ+W+6r7EtwnmYjeVwx5kOGEBpjlBfPlzGlTNvHc="
      "freesmlauncher.cachix.org-1:Jcp5Q9wiLL+EDv8Mh7c6L9xGk+lXr7/otpKxMOuBuDs="
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  inputs = {
    asus-numberpad-driver = {
      url = "github:asus-linux-drivers/asus-numberpad-driver/v7.3.1";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    freesmlauncher.url = "github:FreesmTeam/FreesmLauncher/develop";

    # Luciole, gestionnaire de fichiers de l'équipe Noctalia. Branche cachix
    # pour utiliser les binaires précompilés, sans follows pour garder les
    # chemins du cache valides.
    luciole.url = "github:noctalia-dev/luciole/cachix";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

#    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    multiverse.url = "github:fzakaria/nixpkgs-multiverse";

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Branche cachix : elle pointe vers le dernier commit dont CI a
    # construit les binaires, pour éviter de compiler Umbriel en local.
    # Ne pas faire suivre nixpkgs : Umbriel doit utiliser le nixpkgs
    # verrouillé contre lequel il a été construit, sinon les chemins
    # du store ne correspondent plus au cache binaire (doc officielle).
    # Le cache https://noctalia.cachix.org est déjà dans nixConfig
    # ci-dessus et dans common/system/caches.nix, il n'y a rien à y ajouter.
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      myConfig = import ./config.nix;
      repoSource = nixpkgs.lib.fileset.toSource {
        root = ./.;
        # Cette liste doit rester alignée avec les paths-ignore de
        # .github/workflows/build-installer-iso.yml.
        fileset = nixpkgs.lib.fileset.difference ./.
          (nixpkgs.lib.fileset.unions [ ./.github ./README.md ./.gitignore ]);
      };
    in
    {
      nixosConfigurations.installer = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
          modulesPath = "${nixpkgs}/nixos/modules";
          inherit repoSource;
        };
        modules = [ ./installer/iso.nix ];
      };

      nixosConfigurations.ZenBook-13 = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs myConfig; };
        modules = [ ./hosts/ZenBook-13/configuration.nix ];
      };

      nixosConfigurations.V145-15AST = nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs myConfig; };
        modules = [ ./hosts/V145-15AST/configuration.nix ];
      };
      
      nixosConfigurations.USB = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs myConfig; };
          modules = [ ./hosts/USB/configuration.nix ];
      };
    };
}
