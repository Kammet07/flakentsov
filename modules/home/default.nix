{ config, inputs, ... }: {
  imports = [
    inputs.home-manager.nixosModules.home-manager
  ];

  home-manager.users.${config.owner} = {
    imports = [
      ./niri.nix
      ./noctalia.nix
      # TODO: ./fish.nix
      ./foot.nix
      ./gtk.nix
      ./common.nix
      ./xdg.nix
      ./gaming.nix
    ];

    home = {
      stateVersion = "26.05";
      username = config.owner;
      homeDirectory = config.users.users.${config.owner}.home;
    };
  };


  # programs.home-manager.enable = true;


}


