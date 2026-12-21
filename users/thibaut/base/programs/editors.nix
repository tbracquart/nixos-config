{ pkgs, ... }:

let
  mimeTypes = import ../desktop/mime-types.nix;

  freshEditorIcon = pkgs.runCommand "fresh-editor-icon" { } ''
    install -Dm644 ${pkgs.fresh-editor.src}/docs/icons/linux/hicolor/256x256/apps/fresh.png \
      "$out/share/icons/hicolor/256x256/apps/fresh.png"
  '';

  # Entrée bureau commune aux éditeurs lancés dans Alacritty : seuls le
  # nom, le commentaire, la commande, l'icône et la classe de fenêtre
  # changent d'un éditeur à l'autre.
  mkEditorEntry = { name, comment, exec, icon, wmClass }: {
    inherit name comment exec icon;
    genericName = "Éditeur de texte";
    terminal = false;
    type = "Application";
    settings.StartupWMClass = wmClass;
    categories = [ "Development" "TextEditor" "Utility" ];
    mimeType = mimeTypes.editor;
  };
in
{
  programs.helix = {
    enable = true;
    defaultEditor = true;
  };

  # Remplace l'entrée Helix fournie par le paquet sans modifier celui-ci.
  xdg.desktopEntries."Helix" = mkEditorEntry {
    name = "Helix";
    comment = "Ouvrir des fichiers avec Helix dans Alacritty";
    exec = "${pkgs.alacritty}/bin/alacritty --class Helix -e ${pkgs.helix}/bin/hx %F";
    icon = "helix";
    wmClass = "Helix";
  };

  # Fresh utilise uniquement son icône officielle, extraite des sources du paquet.
  xdg.desktopEntries."fresh-editor" = mkEditorEntry {
    name = "Fresh Editor";
    comment = "Ouvrir des fichiers avec Fresh dans Alacritty";
    exec = "${pkgs.alacritty}/bin/alacritty --class Fresh -e ${pkgs.fresh-editor}/bin/fresh %F";
    icon = "${freshEditorIcon}/share/icons/hicolor/256x256/apps/fresh.png";
    wmClass = "Fresh";
  };
}
