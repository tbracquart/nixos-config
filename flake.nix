{
  description = "NixOS + Home Manager Flake pour ZenBook 13, V145-15AST et USB";

  inputs = {
    asus-numberpad-driver = {
      url = "github:asus-linux-drivers/asus-numberpad-driver/58985cd1544d90d7b039a2c418282a3f5a11cd7d";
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
    # Le cache https://noctalia.cachix.org est déjà déclaré dans
    # common/system/caches.nix, il n'y a rien à y ajouter.
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
  };

  outputs = { nixpkgs, ... }@inputs:
    let
      myConfig = import ./config.nix;
      # Les trois hôtes partagent les mêmes arguments spéciaux ; seul
      # le fichier de configuration de chacun change.
      mkHost = configuration: nixpkgs.lib.nixosSystem {
        specialArgs = { inherit inputs myConfig; };
        modules = [ configuration ];
      };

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

      nixosConfigurations.ZenBook-13 = mkHost ./hosts/ZenBook-13/configuration.nix;

      nixosConfigurations.V145-15AST = mkHost ./hosts/V145-15AST/configuration.nix;

      nixosConfigurations.USB = mkHost ./hosts/USB/configuration.nix;
    };
}
