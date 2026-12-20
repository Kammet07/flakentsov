{ config, inputs, ... }: {
  imports = with inputs.nixos-hardware.nixosModules; [
    common-cpu-amd-pstate
    common-gpu-nvidia

    ./hardware-configuration.nix
    ./A14.nix

    ../../modules
  ];

  owner = "kammet";

  networking.hostName = "kammet-nixos-tuf";
  time.timeZone = "Europe/Prague";

  # The UEFI shell's `map -c` identifies the Windows SSD's EFI partition as HD0b.
  boot.loader.systemd-boot.windows.main = {
    title = "Windows";
    efiDeviceHandle = "HD0b";
    sortKey = "microsoft";
  };

  console.keyMap = "colemak";

  # fix copilot button
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main = {
        "leftmeta+leftshift+f23" = "rightcontrol";
      };
    };
  };

  users.users.${config.owner} = {
    isNormalUser = true;
    useDefaultShell = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "input"
      "docker"
      "disk"
    ];
  };

  system.stateVersion = "26.05";

}
