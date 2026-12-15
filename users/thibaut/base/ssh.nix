{ ... }:

{
  # Agent SSH pour ne taper la passphrase de la clé qu'une fois par
  # session, au lieu de la redemander à chaque fetch/push Git.
  services.ssh-agent.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks."*" = {
      addKeysToAgent = "yes";
    };
  };
}
