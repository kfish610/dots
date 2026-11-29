{ ... }:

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

  # Add your SSH public key(s) here before switching (and then optionally set
  # `services.openssh.authorizedKeysInHomedir = false;`):
  # users.users.kfish.openssh.authorizedKeys.keys = [
  #   "ssh-ed25519 AAAA... kfish@klaptop"
  # ];

  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };
  boot.kernelParams = [ "consoleblank=60" ];
}
