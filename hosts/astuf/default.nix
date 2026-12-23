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

  # Render on the Radeon driving the internal panel. DRM node numbers can
  # change between hybrid and battery-saver boots.
  home-manager.users.${config.owner}.programs.niri.settings.debug.render-drm-device =
    "/dev/dri/by-path/pci-0000:66:00.0-render";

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
