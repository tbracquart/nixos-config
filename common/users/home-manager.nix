{ inputs, myConfig, ... }:

{
  # Réglages Home Manager communs à tous les hôtes qui importent common/ :
  # Thibaut reçoit sa base partout, comme son compte système déjà défini
  # dans thibaut.nix. Chaque hôte n'ajoute ensuite que ses variantes
  # (zenbook.nix sur ZenBook-13 et USB, Quentin sur le V145).
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;

    extraSpecialArgs = { inherit inputs myConfig; };

    users.${myConfig.username}.imports = [
      ../../users/thibaut/base
    ];
  };
}
