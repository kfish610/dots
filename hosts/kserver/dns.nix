{ lib, ... }:

let
  lanIp = "192.168.4.100";
  localHosts = [
    "backup"
    "ntfy"
    "photos"
    "status"
    "sync"
  ];
in
{
  # kserver uses its own Unbound resolver directly instead of systemd-resolved
  services.resolved.enable = lib.mkForce false;
  networking.nameservers = lib.mkForce [ "127.0.0.1" ];

  services.unbound = {
    enable = true;
    settings = {
      server = {
        interface = [
          "127.0.0.1"
          lanIp
        ];
        access-control = [
          "127.0.0.0/8 allow"
          "192.168.4.0/22 allow"
          "10.100.0.0/24 allow"
        ];
        local-data = map (h: ''"${h}.kfish.dev. IN A ${lanIp}"'') localHosts;
      };
      forward-zone = [
        {
          name = ".";
          forward-tls-upstream = true;
          forward-addr = [
            "1.1.1.1@853#cloudflare-dns.com"
            "9.9.9.9@853#dns.quad9.net"
          ];
        }
      ];
    };
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2 = {
    allowedTCPPorts = [ 53 ];
    allowedUDPPorts = [ 53 ];
  };
}
