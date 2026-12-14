{ config, pkgs, ... }:

{
  home.file.".config/noctalia/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/noctalia-config.toml";

  home.file.".config/hypr/init.lua".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/hyprland.lua";

  home.file.".config/umbriel/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/umbriel-config.toml";

  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = true;
    extraConfig = ''require("init")'';
  };

  systemd.user.services.hyprland-power-inhibit = {
    Unit = {
      Description = "Inhibit logind power key handling for Hyprland session";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.systemd}/bin/systemd-inhibit --what=handle-power-key --who=Hyprland --why=\"Noctalia power menu\" --mode=block sleep infinity";
      Restart = "on-failure";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
