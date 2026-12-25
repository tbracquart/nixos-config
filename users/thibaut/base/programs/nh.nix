{ config, ... }:

{
  programs.nh = {
    enable = true;

    # Permet de lancer « nh os build » sans préciser le chemin du flake.
    flake = config.my.flakePath;
  };
}
