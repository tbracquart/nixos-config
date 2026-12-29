{ pkgs, inputs, ... }:

{
  home.packages = (with pkgs; [
    alacritty
    btop
    cachix
    celluloid
    devenv
    fastfetch
    freefilesync
    fresh-editor
    gimp
    libreoffice
    peazip
    ripgrep
    tree
    udiskie
    # ytmdesktop : retiré temporairement le 29 décembre 2026, le paquet
    # ne compile plus sur nixos-unstable (installPhase). À remettre
    # quand il recompile.
  ]) ++ [
    inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.freesmlauncher.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.multiverse.packages.${pkgs.stdenv.hostPlatform.system}.mvs
  ];
}
