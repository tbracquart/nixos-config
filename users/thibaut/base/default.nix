{ config, pkgs, lib, inputs, ... }:

{
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "hx";
    NIXCFG = config.my.flakePath;
  };

  gtk = {
    enable = true;

    iconTheme = {
      name = "Tela";
      package = pkgs.tela-icon-theme;
    };
  };

  # Icône NixOS sur le dossier de configuration. Elle est stockée dans
  # les métadonnées GVfs, donc inutile de la reposer à chaque démarrage :
  # on ne la pose que si elle manque, et un échec (par exemple au boot,
  # avant que la session utilisateur soit prête) ne doit pas faire
  # échouer toute l'activation Home Manager.
  home.activation.setNixosConfigIcon = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    if ! ${pkgs.glib}/bin/gio info \
      -a metadata::custom-icon-name \
      ${config.my.flakePath} 2>/dev/null \
      | grep -q distributor-logo-nixos; then
      ${pkgs.glib}/bin/gio set \
        -t string \
        ${config.my.flakePath} \
        metadata::custom-icon-name \
        distributor-logo-nixos || true
    fi
  '';

  imports = [
    ./options.nix
    ./packages.nix
    ./editors.nix
    ./mime.nix
    ./git.nix
    ./ssh.nix
    ./fish.nix
    ./firefox.nix
  ];
}
