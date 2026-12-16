{ config, pkgs, ... }:
{
  home.packages = with pkgs; [
    vulkan-tools
    protontricks
    winetricks
    ludusavi
  ];

  xdg.configFile."MangoHud/MangoHud.conf".text = ''
    gpu_name
    gpu_stats
    gpu_power
    gpu_temp
    cpu_stats
    cpu_temp
    vram
    fps
    frame_timing
    gamemode
    fps_metrics=avg,0.01
    output_folder=${config.xdg.userDirs.documents}
  '';

  # makes steam download a lot faster
  home.file.".local/share/Steam/steam_dev.cfg".text = ''
    @nClientDownloadEnableHTTP2PlatformLinux 0
    @fDownloadRateImprovementToAddAnotherConnection 1.0
  '';
}
