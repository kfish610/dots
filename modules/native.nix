{ ... }:

{
  # Use systemd-boot under UEFI
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use chrony for time synchronization (instead of systemd-timesyncd)
  services.chrony.enable = true;

  zramSwap.enable = true;

  systemd.oomd.enable = false;

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
  };
}
