{ lib, pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ../../modules/base.nix
    ../../modules/native.nix
    ../../modules/gui.nix
  ];

  networking.hostName = "klaptop";

  boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.initrd.luks.devices."cryptroot" = {
    device = lib.mkDefault "/dev/disk/by-partlabel/NIXROOT";
    allowDiscards = true;
  };

  services.automatic-timezoned.enable = true;

  # For dms battery status
  services.upower.enable = true;

  services.tlp = {
    enable = true;
    pd.enable = true;
  };

  services.fprintd.enable = true;

  boot.kernel.sysctl."vm.swappiness" = 180;

  boot.loader.systemd-boot.windows."11" = {
    efiDeviceHandle = "HD0b";
    sortKey = "0_windows";
  };

  # Logitech/Solaar
  hardware.logitech.wireless.enable = true;
  programs.solaar.enable = true;
}
