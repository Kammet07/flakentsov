{ lib, osConfig, ... }:
{
  programs.noctalia = {
    enable = true;
    systemd.enable = true;

    settings = {
      audio.enable_sounds = false;

      bar.default = {
        position = "top";
        font_family = "monospace";
        scale = 1.1;
        margin_edge = 10;
        margin_ends = 10;
        concave_edge_corners = false;
        widget_spacing = 10;

        start = [
          "launcher"
          "wallpaper"
          "workspaces"
          "privacy"
        ];
        center = [
          "clock"
          "media"
          "profile"
        ];
        end = [
          "tray"
          "notifications"
          "clipboard"
          "network"
          "bluetooth"
          "volume"
          "brightness"
          "battery"
          "control-center"
          "session"
        ];
      };

      control_center = {
        sidebar = "full";
        shortcuts = [
          { type = "caffeine"; }
          { type = "wifi"; }
          { type = "notification"; }
          { type = "bluetooth"; }
          { type = "wallpaper"; }
        ];
      };

      dock = {
        enabled = true;
        auto_hide = true;
        reserve_space = false;
        show_dots = true;
      };

      shell = {
        settings_show_advanced = true;
        panel = {
          clipboard_placement = "attached";
          open_near_click_clipboard = true;
          open_near_click_control_center = true;
          open_near_click_session = true;
          open_near_click_wallpaper = true;
        };
        screenshot = {
          annotate = true;
          confirm_region = true;
          skip_annotate_on_copy_save = true;
        };
      };

      theme = {
        builtin = "Nord";
        mode = "dark";
        source = "wallpaper";
        wallpaper_scheme = "m3-content";
      };

      plugins.enabled = [ "local/asus-profile" ];

      widget = {
        clock.format = "{:%Y-%m-%d %H:%M.%S}";
        control-center.glyph = "layout-filled";
        media = {
          art_size = 20;
          hide_when_no_media = true;
          max_length = 350;
          title_scroll = "on_hover";
        };
        profile.type = "local/asus-profile:profile";
        tray.capsule = true;
      };
    };
  };

  xdg.dataFile = {
    "noctalia/plugins/asus-profile/plugin.toml".text = ''
      id = "local/asus-profile"
      name = "ASUS Power Profile"
      version = "1.2.0"
      plugin_api = 24

      [[widget]]
      id = "profile"
      name = "ASUS Power Profile"
      entry = "widget.luau"

      [widget.actions]
      left = "panel-toggle local/asus-profile:picker"

      [[panel]]
      id = "picker"
      name = "ASUS Power"
      entry = "picker.luau"
      width = 240
      height = 240
      placement = "attached"
      open_near_click = true
    '';
    "noctalia/plugins/asus-profile/widget.luau".text = ''
      local profilePath = "/sys/firmware/acpi/platform_profile"

      local function showProfile(contents)
          local profile = contents and contents:match("^%s*(%S+)%s*$")
          if profile then
              local label = profile:gsub("^%l", string.upper):gsub("-", " ")
              barWidget.setText(label)
          else
              barWidget.setText("Profile unavailable")
          end
      end

      function update()
          noctalia.setUpdateInterval(2000)
          noctalia.readFileAsync(profilePath, showProfile)
      end
    '';
    "noctalia/plugins/asus-profile/picker.luau".text = ''
      local asusctl = "${lib.getExe' osConfig.services.asusd.package "asusctl"}"
      local profilePath = "/sys/firmware/acpi/platform_profile"
      local profiles = {
          { id = "quiet", label = "Quiet" },
          { id = "balanced", label = "Balanced" },
          { id = "performance", label = "Performance" },
      }
      local switching = false
      local activeProfile
      local chargeLimit
      local selectedLimit
      local chargeLimitBusy = false
      local renderPicker

      local function readProfile(callback)
          if not noctalia.readFileAsync(profilePath, function(contents)
              callback(contents and contents:match("%S+"))
          end) then
              callback(nil)
          end
      end

      local function selectProfile(choice)
          if switching then
              return
          end

          local function finish(active)
              switching = false
              if active == choice.id then
                  panel.close()
              else
                  noctalia.notifyError("ASUS Power Profile", "Could not switch to " .. choice.label .. ".")
              end
          end

          switching = true
          if not noctalia.runAsync({ asusctl, "profile", "set", choice.id }, function()
              readProfile(finish)
          end) then
              finish(nil)
          end
      end

      local function readChargeLimit(callback)
          if not noctalia.runAsync({ asusctl, "battery", "info" }, function(result)
              local limit = result.exitCode == 0 and tonumber(result.stdout:match("(%d+)%%"))
              callback(limit or nil)
          end) then
              callback(nil)
          end
      end

      local function applyChargeLimit()
          if chargeLimitBusy or not chargeLimit or selectedLimit == chargeLimit then
              return
          end

          local requestedLimit = selectedLimit
          chargeLimitBusy = true
          renderPicker()

          local function finish(limit)
              chargeLimitBusy = false
              chargeLimit = limit
              if limit ~= requestedLimit then
                  noctalia.notifyError("Battery charge limit", "Could not confirm a " .. requestedLimit .. "% charge limit.")
              end
              renderPicker()
          end

          if not noctalia.runAsync({ asusctl, "battery", "limit", tostring(requestedLimit) }, function()
              readChargeLimit(finish)
          end) then
              finish(chargeLimit)
          end
      end

      function renderPicker()
          local controls = {}
          for _, choice in ipairs(profiles) do
              table.insert(controls, ui.button({
                  key = choice.id,
                  text = choice.label,
                  variant = activeProfile == choice.id and "primary" or "ghost",
                  controlSize = "sm",
                  contentAlign = "start",
                  onClick = function() selectProfile(choice) end,
              }))
          end

          table.insert(controls, ui.separator({ spacing = 4 }))
          local chargeLabel = "Charge limit unavailable"
          if chargeLimit then
              chargeLabel = string.format("Charge limit %d%%", chargeLimit)
          elseif chargeLimitBusy then
              chargeLabel = "Reading charge limit…"
          end
          table.insert(controls, ui.label({ key = "charge-label", text = chargeLabel }))

          if chargeLimit then
              table.insert(controls, ui.slider({
                  key = "charge-limit",
                  min = 20,
                  max = 100,
                  step = 1,
                  value = selectedLimit,
                  controlSize = "sm",
                  enabled = not chargeLimitBusy,
                  onChange = function(value)
                      local limit = tonumber(value)
                      if limit and not chargeLimitBusy then
                          selectedLimit = limit
                          renderPicker()
                      end
                  end,
              }))
              table.insert(controls, ui.button({
                  key = "apply-charge-limit",
                  text = chargeLimitBusy and "Applying…" or string.format("Apply %d%%", selectedLimit),
                  variant = "primary",
                  controlSize = "sm",
                  enabled = not chargeLimitBusy and selectedLimit ~= chargeLimit,
                  onClick = applyChargeLimit,
              }))
          end

          panel.render(ui.column({ gap = 4, padding = 8, align = "stretch" }, controls))
      end

      function onOpen()
          if not chargeLimitBusy then
              chargeLimitBusy = true
              chargeLimit = nil
              readChargeLimit(function(limit)
                  chargeLimitBusy = false
                  chargeLimit = limit
                  selectedLimit = limit
                  renderPicker()
              end)
          end
          renderPicker()
          readProfile(function(active)
              activeProfile = active
              renderPicker()
          end)
      end
    '';
  };
}
