{ config, ... }:

{
  imports = [
    ./hardware.nix
    ../../modules/base.nix
    ../../modules/native.nix
  ];

  networking.hostName = "kserver";

  boot.loader.systemd-boot.configurationLimit = 10;
  security.sudo.execWheelOnly = true;

  nix-mineral = {
    enable = true;
    preset = [
      "compatibility"
      "performance"
    ];
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      AuthenticationMethods = "publickey";
      PermitRootLogin = "no";
      AllowUsers = [ "kfish" ];
      AllowAgentForwarding = false;
      LogLevel = "VERBOSE";
    };
  };

  users.users.kfish.openssh.authorizedKeys.keys = builtins.attrValues (
    (import ../../secrets/keys.nix).users
  );

  boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
  boot.kernelModules = [ "msi-ec" ];

  # Cap battery at 60%, reset persistent MSI Center fan/shift state, and turn off LEDs/webcam
  systemd.services.msi-ec-setup = {
    description = "Configure MSI EC for server operation";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      set_sysfs() { [ -w "$1" ] && echo "$2" > "$1" || true; }

      set_sysfs /sys/class/power_supply/BAT1/charge_control_end_threshold 60
      set_sysfs /sys/devices/platform/msi-ec/shift_mode comfort
      set_sysfs /sys/devices/platform/msi-ec/fan_mode auto
      set_sysfs /sys/devices/platform/msi-ec/cooler_boost off
      set_sysfs /sys/devices/platform/msi-ec/webcam off
      set_sysfs /sys/class/leds/msiacpi::kbd_backlight/brightness 0
    '';
  };

  services.thermald.enable = true;
  services.smartd.enable = true;

  # Cleanly shut down on long power outages (default HybridSleep fails without swap)
  services.upower = {
    enable = true;
    criticalPowerAction = "PowerOff";
  };

  services.logind.settings.Login.HandleLidSwitch = "ignore";
  boot.kernelParams = [ "consoleblank=60" ];
}
