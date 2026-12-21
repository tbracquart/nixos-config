{ config, ... }:

{
  home.stateVersion = "26.05";
  programs.home-manager.enable = true;

  home.sessionVariables = {
    EDITOR = "hx";
    NIXCFG = config.my.flakePath;
  };
}
