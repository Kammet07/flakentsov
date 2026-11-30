{ config, inputs, ... }: {
  imports = with inputs.nixos-hardware.nixosModules; [
    common-cpu-amd-pstate
    common-gpu-nvidia-sync

    ./hardware-configuration.nix
    ./A14.nix

    ../../modules
  ];

  owner = "kammet";

  networking.hostName = "kammet-nixos-tuf";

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
