{ config, pkgs, ... }:

let
  # Entrées de la configuration Noctalia à lier dans ~/.config/noctalia :
  # les dossiers de thème et les fichiers seuls.
  noctaliaEntries = [
    "bar"
    "config.toml"
    "desktop"
    "lockscreen"
    "plugins"
    "shell.toml"
    "system"
    "theme.toml"
  ];
in
{
  home.file =
    builtins.listToAttrs (
      map (entry: {
        name = ".config/noctalia/${entry}";
        value.source =
          config.lib.file.mkOutOfStoreSymlink
            "${config.my.flakePath}/users/thibaut/dotfiles/noctalia/${entry}";
      }) noctaliaEntries
    )
    // {
      ".config/umbriel/config.toml".source =
        config.lib.file.mkOutOfStoreSymlink
          "${config.my.flakePath}/users/thibaut/dotfiles/umbriel-config.toml";
    };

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
