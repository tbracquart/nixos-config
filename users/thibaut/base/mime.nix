{ lib, ... }:

let
  mimeTypes = import ./mime-types.nix;
in
{
  # Les associations MIME sont déclarées dans la configuration et gérées
  # par Home Manager, plutôt que modifiées impérativement à l'activation.
  xdg.mimeApps = {
    enable = true;
    defaultApplications = lib.genAttrs mimeTypes.editor (_: [ "Helix.desktop" ]);
  };
}
