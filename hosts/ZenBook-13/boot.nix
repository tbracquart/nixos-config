{
  boot = {
    loader = {
      efi.canTouchEfiVariables = true;
      timeout = 1;
    };

    # Paramètres propres au GPU Intel du ZenBook ; ils s'ajoutent
    # aux paramètres silencieux du module commun.
    kernelParams = [
      "i915.force_probe=!9a49"
      "xe.force_probe=9a49"
    ];

    resumeDevice = "/dev/mapper/luks-a0f369c9-319a-4e22-ac5f-7b5a191b22e8";

    initrd = {
      kernelModules = [ "xe" ];
      luks.devices."luks-a0f369c9-319a-4e22-ac5f-7b5a191b22e8".device =
        "/dev/disk/by-uuid/a0f369c9-319a-4e22-ac5f-7b5a191b22e8";
    };
  };
}
