{ config, lib, pkgs, ... }: {
  programs.niri.settings = {
    xwayland-satellite.path = lib.getExe pkgs.xwayland-satellite;

#    spawn-at-startup = [
#      "noctalia"
#    ];

    input = {
      keyboard = {
        xkb.layout = "us";
        xkb.variant = "colemak";
      };

      touchpad = {
        tap = true;
        accel-speed = 0.0;
        accel-profile = "adaptive";
        natural-scroll = false;
        scroll-factor = 0.5;
        scroll-method = "two-finger";

      };
      
      focus-follows-mouse = {
        enable = true;
        max-scroll-amount = "0%";
      };

      mouse.accel-profile = "flat";

    };

    cursor = {
      theme = config.home.pointerCursor.name;
      inherit (config.home.pointerCursor) size;
    };

    outputs = {
      "eDP-1" = {
        mode = {
          width = 2560;
          height = 1600;
        };
        scale = 1.5;
        position = { 
          x = 0; 
          y = 0; 
        };
      };
      "eDP-2" = {
        mode = {
          width = 2560;
          height = 1600;
        };
        scale = 1.5;
        position = { 
          x = 0; 
          y = 0; 
        };
      };
      "ASUSTek COMPUTER INC ASUS VG34V N7LMTF092580" = {
        mode = {
          width = 3440;
          height = 1440;
        };

        scale = 1.0;
        position = { 
          x = 1707; 
          y = 0; 
        };
      };
    };


    layout = {
      gaps = 16;
      center-focused-column = "never";
      preset-column-widths = [
        { proportion = 0.33333; }
        { proportion = 0.5; }
        { proportion = 0.66667; }
      ];
      default-column-width.proportion = 0.5;

      focus-ring = {
        width = 3;
        active.color = "#7fc8ff";
        inactive.color = "#505050";
      };

      border = {
        enable = true;
        width = 2;
        active.color = "#000000";
        inactive.color = "#000000";
        urgent.color = "#9b0000";
      };

      shadow = {
        enable = true;
        softness = 30;
        spread = 5;
        offset = {
          x = 0;
          y = 0;
        };
        color = "#0007";
      };

      struts = {
        left = 32;
        right = 32;
      };

      background-color = "transparent";
    };

    # Quickshell draws the desktop backdrop; keep that layer behind workspaces
    # and visible in the overview instead of treating it like a regular panel.
    layer-rules = [
      {
        matches = [ { namespace = "^noctalia-wallpaper"; } ];
        place-within-backdrop = true;
      }
      {
        matches = [ { namespace = "^noctalia-notification$"; } ];
        block-out-from = "screencast";
      }
    ];

    # The shell backdrop already has depth, so the overview workspace shadow
    # just adds visual noise.
    overview.workspace-shadow.enable = false;

    hotkey-overlay.skip-at-startup = true;
    # Prefer server-side decorations so niri can draw borders and rounded
    # corners around the actual window geometry.
    prefer-no-csd = true;
    screenshot-path = "~/pictures/screenshots/niri_%Y-%m-%d_%H-%M-%S.png";

    animations.slowdown = 1;

    window-rules = [
      {
        matches = [
          { title = "^Picture-in-Picture$"; }
          { app-id = "nm-openconnect-auth-dialog"; }
        ];
        open-floating = true;
      }
      {
        geometry-corner-radius =
          let
            radius = 10.0;
          in
          {
            top-left = radius;
            top-right = radius;
            bottom-right = radius;
            bottom-left = radius;
          };
        clip-to-geometry = true;
      }
      {
        # Steam notification windows have generated titles; pin them to a
        # stable corner instead of letting them float near the focused column.
        matches = [
          {
            app-id = "steam";
            title = "^notificationtoasts_\\d+_desktop$";
          }
        ];
        default-floating-position = {
          x = 10;
          y = 10;
          relative-to = "bottom-right";
        };
      }
      {
        # Make the active window cast target visibly different from a normal
        # focused window while screen sharing.
        matches = [ { is-window-cast-target = true; } ];
        focus-ring = {
          active.color = "#f38ba8";
          inactive.color = "#7d0d2d";
        };
        border.inactive.color = "#7d0d2d";
        shadow.color = "#7d0d2d70";
        tab-indicator = {
          active.color = "#f38ba8";
          inactive.color = "#7d0d2d";
        };
      }
    ];


    binds = {
      "Mod+Shift+Slash".action.show-hotkey-overlay = [ ];

      "Mod+Return" = {
        hotkey-overlay.title = "Open a Terminal: footclient";
        action.spawn = [
          "footclient"
          "--no-wait"
          # "foot"
        ];
      };

      "Mod+S" = {
        action.spawn-sh = "noctalia msg panel-toggle launcher";
      };

      "Mod+Q" = {
        repeat = false;
        action.close-window = [ ];
      };

      "Mod+Backspace" = {
        hotkey-overlay.title = "Lock the Screen";
        action.spawn-sh = "loginctl lock-session";
      };
      
      "Mod+Shift+S" = {
        hotkey-overlay.title = "Open Screenshot UI";
        action.spawn = [
          "noctalia"
          "msg"
          "screenshot-region"
        ];
      };

      "XF86AudioRaiseVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02+";
      };
      "XF86AudioLowerVolume" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.02-";
      };
      "XF86AudioMute" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
      };
      "XF86AudioMicMute" = {
        allow-when-locked = true;
        action.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
      };
      "XF86AudioPrev".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "previous"
      ];
      "XF86AudioNext".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "next"
      ];
      "XF86AudioPlay".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "play-pause"
      ];
      "XF86AudioMedia".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "play-pause"
      ];

      "Mod+Comma".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "previous"
      ];
      "Mod+Period".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "next"
      ];
      "Mod+Slash".action.spawn = [
        "playerctl"
        "--player=spotify,%any"
        "play-pause"
      ];


      "XF86MonBrightnessUp" = {
        allow-when-locked = true;
        action.spawn = [
          "brightnessctl"
          "--class=backlight"
          "set"
          "10%+"
        ];
      };
      "XF86MonBrightnessDown" = {
        allow-when-locked = true;
        action.spawn = [
          "brightnessctl"
          "--class=backlight"
          "set"
          "10%-"
        ];
      };

      # "Ctrl+Alt+A" = {
      #   action.spawn-sh = "code";
      # };

      # "Ctrl+Alt+Delete" = {
      #   repeat = false;
      #   action.quit = [ ];
      # };


      "Mod+O" = {
        repeat = false;
        action.toggle-overview = [ ];
      };
      "Mod+Tab" = {
        repeat = false;
        action.toggle-overview = [ ];
      };


      "Mod+Left".action.focus-column-or-monitor-left = [ ];
      "Mod+Down".action.focus-window-or-monitor-down = [ ];
      "Mod+Up".action.focus-window-or-monitor-up = [ ];
      "Mod+Right".action.focus-column-or-monitor-right = [ ];
      # "Mod+H".action.focus-column-or-monitor-left = [ ];
      # "Mod+J".action.focus-window-or-monitor-down = [ ];
      # "Mod+K".action.focus-window-or-monitor-up = [ ];
      # "Mod+L".action.focus-column-or-monitor-right = [ ];

      "Mod+Ctrl+Left".action.move-column-left-or-to-monitor-left = [ ];
      "Mod+Ctrl+Down".action.move-column-to-monitor-down = [ ];
      "Mod+Ctrl+Up".action.move-column-to-monitor-up = [ ];
      "Mod+Ctrl+Right".action.move-column-right-or-to-monitor-right = [ ];
      # "Mod+Ctrl+H".action.move-column-left-or-to-monitor-left = [ ];
      # "Mod+Ctrl+J".action.move-column-to-monitor-down = [ ];
      # "Mod+Ctrl+K".action.move-column-to-monitor-up = [ ];
      # "Mod+Ctrl+L".action.move-column-right-or-to-monitor-right = [ ];

      "Mod+Home".action.focus-column-first = [ ];
      "Mod+End".action.focus-column-last = [ ];
      "Mod+Ctrl+Home".action.move-column-to-first = [ ];
      "Mod+Ctrl+End".action.move-column-to-last = [ ];

      "Mod+Shift+Left".action.focus-monitor-left = [ ];
      "Mod+Shift+Down".action.focus-monitor-down = [ ];
      "Mod+Shift+Up".action.focus-monitor-up = [ ];
      "Mod+Shift+Right".action.focus-monitor-right = [ ];
      # "Mod+Shift+H".action.focus-monitor-left = [ ];
      # "Mod+Shift+J".action.focus-monitor-down = [ ];
      # "Mod+Shift+K".action.focus-monitor-up = [ ];
      # "Mod+Shift+L".action.focus-monitor-right = [ ];

      "Mod+Page_Down".action.focus-workspace-down = [ ];
      "Mod+Page_Up".action.focus-workspace-up = [ ];
      "Mod+BracketLeft".action.focus-workspace-up = [ ];
      "Mod+BracketRight".action.focus-workspace-down = [ ];
      "Mod+Ctrl+Page_Down".action.move-column-to-workspace-down = [ ];
      "Mod+Ctrl+Page_Up".action.move-column-to-workspace-up = [ ];
      "Mod+Ctrl+BracketLeft".action.move-column-to-workspace-up = [ ];
      "Mod+Ctrl+BracketRight".action.move-column-to-workspace-down = [ ];

      "Mod+Shift+Page_Down".action.move-workspace-down = [ ];
      "Mod+Shift+Page_Up".action.move-workspace-up = [ ];
      "Mod+Shift+BracketLeft".action.move-workspace-up = [ ];
      "Mod+Shift+BracketRight".action.move-workspace-down = [ ];

      "Mod+WheelScrollDown" = {
        cooldown-ms = 150;
        action.focus-workspace-down = [ ];
      };
      "Mod+WheelScrollUp" = {
        cooldown-ms = 150;
        action.focus-workspace-up = [ ];
      };
      "Mod+Ctrl+WheelScrollDown" = {
        cooldown-ms = 150;
        action.move-column-to-workspace-down = [ ];
      };
      "Mod+Ctrl+WheelScrollUp" = {
        cooldown-ms = 150;
        action.move-column-to-workspace-up = [ ];
      };

      "Mod+WheelScrollRight".action.focus-column-right = [ ];
      "Mod+WheelScrollLeft".action.focus-column-left = [ ];
      "Mod+Ctrl+WheelScrollRight".action.move-column-right = [ ];
      "Mod+Ctrl+WheelScrollLeft".action.move-column-left = [ ];

      "Mod+Shift+WheelScrollDown".action.focus-column-right = [ ];
      "Mod+Shift+WheelScrollUp".action.focus-column-left = [ ];

      "Mod+TouchpadScrollDown" = {
        cooldown-ms = 250;
        action.focus-workspace-down = [ ];
      };
      "Mod+TouchpadScrollUp" = {
        cooldown-ms = 250;
        action.focus-workspace-up = [ ];
      };
      "Mod+TouchpadScrollRight" = {
        cooldown-ms = 250;
        action.focus-column-right = [ ];
      };
      "Mod+TouchpadScrollLeft" = {
        cooldown-ms = 250;
        action.focus-column-left = [ ];
      };

      "Mod+1".action.focus-workspace = 1;
      "Mod+2".action.focus-workspace = 2;
      "Mod+3".action.focus-workspace = 3;
      "Mod+4".action.focus-workspace = 4;
      "Mod+5".action.focus-workspace = 5;
      "Mod+6".action.focus-workspace = 6;
      "Mod+7".action.focus-workspace = 7;
      "Mod+8".action.focus-workspace = 8;
      "Mod+9".action.focus-workspace = 9;
      "Mod+Ctrl+1".action.move-column-to-workspace = 1;
      "Mod+Ctrl+2".action.move-column-to-workspace = 2;
      "Mod+Ctrl+3".action.move-column-to-workspace = 3;
      "Mod+Ctrl+4".action.move-column-to-workspace = 4;
      "Mod+Ctrl+5".action.move-column-to-workspace = 5;
      "Mod+Ctrl+6".action.move-column-to-workspace = 6;
      "Mod+Ctrl+7".action.move-column-to-workspace = 7;
      "Mod+Ctrl+8".action.move-column-to-workspace = 8;
      "Mod+Ctrl+9".action.move-column-to-workspace = 9;

      "Mod+Alt+Left".action.consume-or-expel-window-left = [ ];
      "Mod+Alt+Right".action.consume-or-expel-window-right = [ ];

      "Mod+R".action.switch-preset-column-width = [ ];
      "Mod+Shift+R".action.switch-preset-window-height = [ ];
      "Mod+Ctrl+R".action.reset-window-height = [ ];
      "Mod+F".action.maximize-column = [ ];
      "Mod+Shift+F".action.fullscreen-window = [ ];
      "Mod+Ctrl+F".action.expand-column-to-available-width = [ ];

      "Mod+Shift+C".action.center-column = [ ];
      "Mod+Ctrl+C".action.center-visible-columns = [ ];

      "Mod+Minus".action.set-column-width = "-10%";
      "Mod+Equal".action.set-column-width = "+10%";
      "Mod+Shift+Minus".action.set-window-height = "-10%";
      "Mod+Shift+Equal".action.set-window-height = "+10%";

      "Mod+V".action.toggle-window-floating = [ ];
      "Mod+Shift+V".action.switch-focus-between-floating-and-tiling = [ ];
      "Mod+W".action.toggle-column-tabbed-display = [ ];

      "Print".action.screenshot-screen = [ ];
      "Shift+Print".action.screenshot-window = [ ];

      "Mod+Escape" = {
        allow-inhibiting = false;
        action.toggle-keyboard-shortcuts-inhibit = [ ];
      };
      "Ctrl+Alt+Delete" = {
        hotkey-overlay.title = "Open Power Menu";
        repeat = false;
        action.spawn = [
          "noctalia"
          "msg"
          "panel-toggle"
          "session"
        ];
      };
      "Mod+Shift+P".action.power-off-monitors = [ ];

      "Mod+E" = {
        hotkey-overlay.title = "Cast focused window";
        # The cast action needs the focused window id, so this uses niri's JSON
        # output instead of a plain action.
        action.spawn-sh = "niri msg action set-dynamic-cast-window --id $(niri msg -j focused-window | jq .id)";
      };

    };
  };
}

