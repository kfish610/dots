{ config, ... }:

let
  retentionOpts = [
    "--keep-within-daily 7d"
    "--keep-within-weekly 1m"
    "--keep-within-monthly 1y"
  ];

  # Clients are append-only, so kserver runs prune-only jobs locally each week
  mkClientPrune = host: {
    repository = "/srv/restic/${host}";
    passwordFile = config.age.secrets.restic-key.path;
    user = "restic";
    pruneOpts = retentionOpts;
    checkOpts = [ "--read-data-subset=5%" ];
    timerConfig = {
      OnCalendar = "Sun 05:00";
      Persistent = true;
    };
  };
in
{
  age.secrets = {
    restic-key = {
      file = ../../secrets/restic.key.age;
      owner = "restic";
    };
    restic-htpasswd = {
      file = ../../secrets/restic.htpasswd.age;
      owner = "restic";
    };
  };

  services.restic.server = {
    enable = true;
    dataDir = "/srv/restic";
    appendOnly = true;
    privateRepos = true;
    htpasswd-file = config.age.secrets.restic-htpasswd.path;
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2.allowedTCPPorts = [ 8000 ];

  services.restic.backups = {
    local = {
      repository = "/mnt/backup/restic";
      passwordFile = config.age.secrets.restic-key.path;
      initialize = true;
      paths = [
        "/srv"
        "/etc/ssh"
      ];
      exclude = [
        "/srv/restic"
        "/srv/minecraft/world"
      ];
      pruneOpts = retentionOpts;
      checkOpts = [ "--read-data-subset=5%" ];
      timerConfig = {
        OnCalendar = "04:00";
        Persistent = true;
      };
    };

    prune-kdesktop = mkClientPrune "kdesktop";
    prune-klaptop = mkClientPrune "klaptop";
  };

  systemd.services = {
    # Mount /mnt/backup before backing up and fail cleanly if the USB HDD is unplugged
    restic-backups-local.unitConfig.RequiresMountsFor = [ "/mnt/backup" ];
    restic-backups-prune-kdesktop.unitConfig.ConditionPathExists = "/srv/restic/kdesktop/config";
    restic-backups-prune-klaptop.unitConfig.ConditionPathExists = "/srv/restic/klaptop/config";
  };
}
