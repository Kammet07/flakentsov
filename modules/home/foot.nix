{
  pkgs,
  lib,
  config,
  ...
}:
{
  options = {
    programs.foot.fontSize = lib.mkOption {
      type = lib.types.int;
      default = 11;
    };
  };
  config = {
    programs.foot = {
      enable = true;
      server.enable = true;
    };

    # don't kill all of my terminals with nixos-rebuild
    systemd.user.services.foot.Unit.X-RestartIfChanged = "false";

    # use background and foreground from noctalia but override ANSI colors with dracula
    # because the noctalia themes don't create enough contrast
    xdg.configFile."foot/foot.ini".text = ''
      [main]
      term=xterm-256color
      font=monospace:size=${toString config.programs.foot.fontSize}
      pad=12x8

      [colors-dark]
      alpha=0.85

      [scrollback]
      lines=10000
      multiplier=6

      [mouse]
      alternate-scroll-mode=false

      [key-bindings]
      show-urls-launch=XF86Tools
    '';


    home.sessionVariables = {
      TERMINAL = "footclient";
      TERM = "foot";
    };
  };
}
