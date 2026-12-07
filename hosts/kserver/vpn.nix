{
  config,
  lib,
  pkgs,
  ...
}:

{
  age.secrets.wg-kserver.file = ../../secrets/wg-kserver.key.age;

  services.ddclient = {
    enable = true;
    protocol = "porkbun";
    domains = [ "vpn.kfish.dev" ];
    secretsFile = config.age.secrets.porkbun.path;
    usev6 = "disabled";
  };

  # Remap keys in porkbun.env.age to ddclient.conf keys
  systemd.services.ddclient.serviceConfig.ExecStartPre = lib.mkAfter [
    (pkgs.writeShellScript "ddclient-porkbun-keys" ''
      ${pkgs.gnused}/bin/sed -i \
        -e 's/^PORKBUN_API_KEY=/apikey=/' \
        -e 's/^PORKBUN_SECRET_API_KEY=/secretapikey=/' \
        /run/ddclient/ddclient.conf
    '')
  ];

  networking = {
    firewall = {
      allowedUDPPorts = [ 51820 ];
      trustedInterfaces = [ "wg0" ];
    };

    nat = {
      enable = true;
      externalInterface = "enp0s13f0u2u3c2";
      internalInterfaces = [ "wg0" ];
    };

    wireguard.interfaces.wg0 = {
      ips = [ "10.100.0.100/24" ];
      listenPort = 51820;
      privateKeyFile = config.age.secrets.wg-kserver.path;
      peers = [
        {
          name = "kdesktop";
          publicKey = "I+b9OTvFIs71CU/Ugxb6lmhUA+NBbnBoJ3ZSGJNF01U=";
          allowedIPs = [ "10.100.0.50/32" ];
        }
        {
          name = "klaptop";
          publicKey = "QW0PYuiCGGiRn4vtEffZ8eR343dSjbPzWPqnKRPkY2g=";
          allowedIPs = [ "10.100.0.25/32" ];
        }
        {
          name = "kphone";
          publicKey = "FegILBS1HVgVHil7KauWQiYY8SILLxy2N4KaVe24MjY=";
          allowedIPs = [ "10.100.0.10/32" ];
        }
      ];
    };
  };

  # nix-mineral sets net.ipv4.ip_forward = 0, overriding networking.nat's conf.all.forwarding = 1
  boot.kernel.sysctl."net.ipv4.ip_forward" = lib.mkForce 1;
}
