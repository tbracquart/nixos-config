{ config, ... }:

{
  home.stateVersion = "26.05";

  home.sessionVariables = {
    NIXCFG = config.my.flakePath;
  };
}
