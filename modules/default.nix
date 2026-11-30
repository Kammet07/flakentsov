{ lib, ... }: {
  imports = lib.flatten [

    ./niri.nix
    ./networking.nix
    ./systemd-boot.nix
    ./common.nix
    ./sound.nix
    ./bluetooth.nix
    ./laptop.nix

    ./home
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

}

