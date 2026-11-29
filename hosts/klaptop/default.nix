{ ... }:

{
  imports = [
    ./hardware.nix
    ../../modules/base.nix
    ../../modules/native.nix
    ../../modules/gui.nix
  ];

  networking.hostName = "klaptop";

  services.automatic-timezoned.enable = true;

  # For dms battery status
  services.upower.enable = true;

  services.tlp = {
    enable = true;
    pd.enable = true;
  };

  boot.kernel.sysctl."vm.swappiness" = 180;

  boot.loader.systemd-boot = {
    extraInstallCommands = ''
      echo "auto-entries false" >> /boot/loader/loader.conf
    '';
    windows."11" = {
      efiDeviceHandle = "HD0b";
      sortKey = "0_windows";
    };
  };

  # Logitech/Solaar
  hardware.logitech.wireless.enable = true;
  programs.solaar.enable = true;
}
