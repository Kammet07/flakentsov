{
  config,
  pkgs,
  lib,
  ...
}:
let
  wine = pkgs.wineWow64Packages.stagingFull;

  with-gamemode = pkgs.writeShellScriptBin "with-gamemode" ''
    # Keep Steam's overlay preload on the game process only.
    saved_preload="$LD_PRELOAD"
    export LD_PRELOAD=""

    # Match the game mode to the focused output's physical mode.
    mode_args=()
    if read -r width height refresh < <(
      ${lib.getExe' config.programs.niri.package "niri"} msg --json focused-output |
        ${lib.getExe pkgs.jq} -r '
          select(.current_mode != null)
          | (.modes[.current_mode] // empty)
          | [.width, .height, (.refresh_rate / 1000 | round)]
          | @tsv
        '
    ); then
      mode_args=(-w "$width" -h "$height" -r "$refresh")
    fi

    exec gamemoderun \
      gamescope "''${mode_args[@]}" -f -F pixel \
      --mangoapp \
      --force-grab-cursor \
      -- \
      env LD_PRELOAD="$saved_preload" \
      "$@"
  '';
in
{
  environment.systemPackages = [
    with-gamemode
    pkgs.mangohud
    wine
  ];

  programs = {
    steam = {
      enable = true;
      extraCompatPackages = [ pkgs.proton-ge-bin ];
    };

    gamemode = {
      enable = true;
      enableRenice = true;
      settings = {
        general = {
          reaper_freq = 5;
          desiredgov = "performance";
          renice = 10;
          ioprio = 0;
          inhibit_screensaver = 0;
          disable_splitlock = 1;
        };
      };
    };

    gamescope.enable = true;
    gpu-screen-recorder.enable = true;

    # for minecraft
    java.enable = true;
  };

  users.users.${config.owner}.extraGroups = [ "gamemode" ];

  hardware.steam-hardware.enable = true;

  # Xbox wireless controller driver.
  hardware.xone.enable = true;

  boot.kernelModules = [ "ntsync" ];
  boot.binfmt.registrations.wine = {
    magicOrExtension = "MZ";
    interpreter = lib.getExe' wine "wine";
  };
}
