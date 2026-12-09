{ config, lib, ... }:

let
  # Port 443 is forwarded on Eero for public photo share links, so reject WAN traffic on private hosts
  lanOnly = ''
    @blocked not remote_ip 192.168.4.0/22 10.100.0.0/24
    respond @blocked 403
  '';

  mkProxy = target: opts: {
    useACMEHost = "kfish.dev";
    extraConfig =
      lanOnly
      + "reverse_proxy ${target}"
      + lib.optionalString (opts != [ ]) " {\n  ${lib.concatStringsSep "\n  " opts}\n}";
  };
in
{
  security.acme = {
    acceptTerms = true;
    defaults.email = "kfish610@gmail.com";
    certs."kfish.dev" = {
      domain = "*.kfish.dev";
      dnsProvider = "porkbun";
      environmentFile = config.age.secrets.porkbun.path;
    };
  };

  services.caddy = {
    enable = true;
    virtualHosts = {
      "status.kfish.dev" = mkProxy "127.0.0.1:8090" [ ];
      "ntfy.kfish.dev" = mkProxy "[::1]:2586" [ ];
      "backup.kfish.dev" = mkProxy "127.0.0.1:8000" [ ];
      "sync.kfish.dev" = mkProxy "127.0.0.1:8384" [ "header_up Host {upstream_hostport}" ];
      "photos.kfish.dev" = {
        useACMEHost = "kfish.dev";
        extraConfig = ''
          handle /upload* {
            reverse_proxy 127.0.0.1:3001
          }
          @public path /share /share/* /s /s/*
          handle @public {
            reverse_proxy 127.0.0.1:3000
          }
          handle {
            ${lanOnly}
            reverse_proxy 127.0.0.1:2283
          }
        '';
      };
    };
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2 = {
    allowedTCPPorts = [
      80
      443
    ];
    allowedUDPPorts = [ 443 ];
  };
}
