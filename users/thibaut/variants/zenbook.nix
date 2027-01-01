{ config, pkgs, ... }:

{
  home.file.".config/noctalia/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/noctalia/config.toml";

  home.file.".config/noctalia/sections".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/noctalia/sections";

  home.file.".config/umbriel/config.toml".source =
    config.lib.file.mkOutOfStoreSymlink
      "${config.my.flakePath}/users/thibaut/dotfiles/umbriel-config.toml";

  systemd.user.services.noctalia-power-inhibit = {
    Unit = {
      Description = "Inhibit logind power key handling for Noctalia session menu";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.systemd}/bin/systemd-inhibit --what=handle-power-key --who=Noctalia --why=\"Noctalia power menu\" --mode=block sleep infinity";
      Restart = "on-failure";
    };
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };
  };
}
