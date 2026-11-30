{
  powerManagement.enable = true;

  services.displayManager.ly.settings = {
    battery_id = "BAT0";
  };

  services = {
    logind.settings.Login = {
      HandleLidSwitch = "suspend";
      HandleLidSwitchExternalPower = "suspend";
      HandleLidSwitchDocked = "ignore";
    };

    libinput.touchpad = {
      tapping = true;
    };

    upower = {
      enable = true;
      percentageLow = 20;
      percentageCritical = 10;
      percentageAction = 5;
    };

  };


}