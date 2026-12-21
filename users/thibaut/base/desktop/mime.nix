{ lib, ... }:

let
  mimeTypes = import ./mime-types.nix;
in
{
  # Les associations MIME sont déclarées dans la configuration et gérées
  # par Home Manager, plutôt que modifiées impérativement à l'activation.
  # Textes et code vers Helix, images vers l'annotateur Noctalia
  # (entrée cachée fournie par Noctalia, qui doit déjà tourner).
  xdg.mimeApps = {
    enable = true;
    defaultApplications =
      lib.genAttrs mimeTypes.editor (_: [ "Helix.desktop" ])
      // lib.genAttrs mimeTypes.image (_: [ "dev.noctalia.Noctalia.Annotator.desktop" ]);
  };
}
