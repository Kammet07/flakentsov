{ config, lib, pkgs, utils, ... }:
let
  batteryChargeLimit = 75;
  fanDevicePath = "/sys/subsystem/hwmon/devices/asus_fan_curve";
  fanDeviceUnit = "${utils.escapeSystemdPath fanDevicePath}.device";
in
{
  # The RTL8852CE stalls Bluetooth audio during Wi-Fi downloads with firmware
  # 0.27.138.1. Supply the bundled 0.27.56.14 image under the name rtw89 requests.
  # https://bugzilla.redhat.com/show_bug.cgi?id=2349675
  hardware.firmware = lib.mkBefore [
    (pkgs.runCommand "rtl8852ce-wifi-fallback" { } ''
      install -Dm444 ${pkgs.linux-firmware}/lib/firmware/rtw89/rtw8852c_fw.bin \
        "$out/lib/firmware/rtw89/rtw8852c_fw-2.bin"
    '')
  ];

  services.udev.extraRules = ''
    SUBSYSTEM=="hwmon", ATTR{name}=="asus_custom_fan_curve", TAG+="systemd", ENV{SYSTEMD_ALIAS}="${fanDevicePath}"
  '';

  services.asusd = {
    enable = true;

    # asusd requires a complete configuration. Keep the existing power profiles.
    asusdConfig.text = ''
      (
          charge_control_end_threshold: ${toString batteryChargeLimit},
          base_charge_control_end_threshold: ${toString batteryChargeLimit},
          disable_nvidia_powerd_on_battery: true,
          ac_command: "",
          bat_command: "",
          platform_profile_linked_epp: true,
          platform_profile_on_battery: LowPower,
          change_platform_profile_on_battery: true,
          platform_profile_on_ac: Performance,
          change_platform_profile_on_ac: true,
          profile_quiet_epp: Power,
          profile_balanced_epp: BalancePower,
          profile_custom_epp: Performance,
          profile_performance_epp: Performance,
          ac_profile_tunings: {},
          dc_profile_tunings: {},
          armoury_settings: {},
      )
    '';

    fanCurvesConfig.text = ''
      (
          profiles: (
              balanced: [
                  (
                      fan: CPU,
                      pwm: (15, 23, 46, 56, 69, 92, 115, 196),
                      temp: (35, 50, 60, 66, 68, 70, 75, 99),
                      enabled: true,
                  ),
                  (
                      fan: GPU,
                      pwm: (8, 20, 38, 48, 64, 87, 107, 186),
                      temp: (35, 50, 60, 66, 68, 70, 75, 99),
                      enabled: true,
                  ),
              ],
              performance: [
                  (
                      fan: CPU,
                      pwm: (33, 56, 92, 115, 133, 150, 196, 252),
                      temp: (35, 55, 63, 64, 67, 71, 75, 99),
                      enabled: true,
                  ),
                  (
                      fan: GPU,
                      pwm: (31, 48, 87, 107, 125, 143, 186, 252),
                      temp: (35, 55, 63, 64, 67, 71, 75, 99),
                      enabled: true,
                  ),
              ],
              quiet: [
                  (
                      fan: CPU,
                      pwm: (3, 15, 23, 46, 56, 69, 92, 196),
                      temp: (35, 50, 58, 61, 64, 67, 70, 99),
                      enabled: true,
                  ),
                  (
                      fan: GPU,
                      pwm: (3, 8, 20, 38, 48, 64, 87, 186),
                      temp: (35, 50, 58, 61, 64, 67, 70, 99),
                      enabled: true,
                  ),
              ],
              custom: [],
          ),
      )
    '';
  };

  systemd.units.${fanDeviceUnit}.text = ''
    [Unit]
    JobTimeoutSec=15s
  '';

  systemd.services.asusd = {
    wantedBy = [ "multi-user.target" ];
    wants = [ fanDeviceUnit ];
    after = [ fanDeviceUnit ];
    restartTriggers = [
      config.environment.etc."asusd/asusd.ron".source
      config.environment.etc."asusd/fan_curves.ron".source
    ];
  };
}
