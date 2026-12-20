{ config, ... }:

{
  imports = [
    ./backup.nix
    ./caddy.nix
    ./dns.nix
    ./hardware.nix
    ./immich.nix
    ./minecraft.nix
    ./monitoring.nix
    ./syncthing.nix
    ./vpn.nix
    ../../modules/base.nix
    ../../modules/native.nix
  ];

  networking.hostName = "kserver";

  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
  };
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

  age = {
    identityPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
    secrets.porkbun.file = ../../secrets/porkbun.env.age;
  };

  boot.extraModulePackages = [ config.boot.kernelPackages.msi-ec ];
  boot.kernelModules = [ "msi-ec" ];
  # EC is 13P3EMS1.105 (same map as .107); drop once nixpkgs' msi-ec updates past 2026-08-02 for 13P3EMS1.1 prefix matching
  boot.extraModprobeConfig = "options msi-ec firmware=13P3EMS1.107";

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
  services.smartd = {
    enable = true;
    # Don't wake a spun-down HDD every 30m just to poll SMART (force check after 48 skips = 24h)
    defaults.autodetected = "-a -n standby,48,q";
  };

  # Cleanly shut down on long power outages (default HybridSleep fails without swap)
  services.upower = {
    enable = true;
    criticalPowerAction = "PowerOff";
  };

  services.logind.settings.Login.HandleLidSwitch = "ignore";
  systemd.targets = {
    sleep.enable = false;
    suspend.enable = false;
    hibernate.enable = false;
    hybrid-sleep.enable = false;
  };
  boot.kernelParams = [ "consoleblank=60" ];
}
