{ inputs, myConfig, ... }:

{
  # Réglages Home Manager génériques, communs à tous les hôtes qui
  # importent common/. Aucun utilisateur n'est déclaré ici : chaque
  # hôte choisit explicitement ses utilisateurs Home Manager et la
  # configuration de chacun, sans imposer celle de Thibaut aux autres.
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs myConfig; };
  };
}
