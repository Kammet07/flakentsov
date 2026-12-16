{ lib, ... }:
{
  imports = [
    ./niri.nix
    ./networking.nix
    ./systemd-boot.nix
    ./common.nix
    ./sound.nix
    ./bluetooth.nix
    ./laptop.nix
    ./nautilus.nix
    ./virtualisation.nix
    ./gaming.nix

    ./home
  ];

  options.owner = lib.mkOption {
    type = lib.types.str;
    description = "Username of the primary account on this host.";
  };

  config.nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

}

