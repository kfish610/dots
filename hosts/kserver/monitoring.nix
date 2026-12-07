{ config, pkgs, ... }:

{
  age.secrets.healthchecks.file = ../../secrets/healthchecks.key.age;

  services.ntfy-sh = {
    enable = true;
    settings = {
      base-url = "http://192.168.4.100:2586";
      listen-http = ":2586";
      cache-duration = "72h";
    };
  };

  services.beszel = {
    hub = {
      enable = true;
      host = "0.0.0.0";
    };
    agent = {
      enable = true;
      smartmon = {
        enable = true;
        deviceAllow = [
          "/dev/nvme0"
          "/dev/sda"
        ];
      };
      environment = {
        LISTEN = "127.0.0.1:45876";
        KEY = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGkEthx/Y09pKcXChvDM+zFjz0c9Q2iic+zOPyjS36OZ";
        GPU_COLLECTOR = [ "intel_gpu_top" ];
      };
    };
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2.allowedTCPPorts = [
    2586
    8090
  ];

  # Dead-man's switch for outages kserver cannot report itself (power/ISP loss)
  systemd.services.healthcheck = {
    description = "Ping Healthchecks.io heartbeat";
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
    script = ''
      key=$(tr -d '\n' < ${config.age.secrets.healthchecks.path})
      ${pkgs.curl}/bin/curl -fsS --retry 3 --max-time 10 "https://hc-ping.com/$key/kserver" >/dev/null
    '';
    serviceConfig.Type = "oneshot";
  };

  systemd.timers.healthcheck = {
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "2min";
      OnUnitActiveSec = "10min";
    };
  };
}
