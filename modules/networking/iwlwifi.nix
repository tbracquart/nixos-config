{ config, lib, ... }:

let
  cfg = config.my.networking.iwlwifi;
in
{
  options.my.networking.iwlwifi.stabilize = {
    enable = lib.mkEnableOption "la stabilisation du Wi-Fi Intel iwlwifi";
  };

  config = lib.mkIf cfg.stabilize.enable {
    # Le firmware de l'AX201 du ZenBook plante régulièrement au
    # démarrage (Microcode SW error / ADVANCED_SYSASSERT) puis redémarre.
    # Désactiver l'économie d'énergie Wi-Fi agressive et forcer
    # l'agrégation TX limite ces resets, en gardant le 802.11ax.
    boot.extraModprobeConfig = ''
      options iwlwifi power_save=0 uapsd_disable=3 11n_disable=8
      options iwlmvm power_scheme=1
    '';

    networking.networkmanager.wifi.powersave = false;
  };
}
