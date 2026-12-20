{ ... }:

{
  boot.loader.efi.canTouchEfiVariables = true;

  # Use chrony for time synchronization (instead of systemd-timesyncd)
  services.chrony.enable = true;

  # Use systemd-resolved for DNS resolution
  networking.nameservers = [
    "1.1.1.1#one.one.one.one"
    "9.9.9.9#dns.quad9.net"
  ];

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSOverTLS = true;
      Domains = [ "~." ];
    };
  };

  zramSwap.enable = true;

  systemd.oomd.enable = false;

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
  };
}
