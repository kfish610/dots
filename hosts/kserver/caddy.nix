{ config, lib, ... }:

let
  mkProxy = target: opts: {
    useACMEHost = "kfish.dev";
    extraConfig =
      "reverse_proxy ${target}"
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
