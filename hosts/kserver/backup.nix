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
    listenAddress = "127.0.0.1:8000";
    dataDir = "/srv/restic";
    appendOnly = true;
    privateRepos = true;
    htpasswd-file = config.age.secrets.restic-htpasswd.path;
  };

  services.restic.backups = {
    kserver = {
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

    kdesktop = mkClientPrune "kdesktop";
    klaptop = mkClientPrune "klaptop";
  };

  systemd.services = {
    # Mount /mnt/backup before backing up and fail cleanly if the USB HDD is unplugged
    restic-backups-kserver.unitConfig.RequiresMountsFor = [ "/mnt/backup" ];
    restic-backups-kdesktop.unitConfig.ConditionPathExists = "/srv/restic/kdesktop/config";
    restic-backups-klaptop.unitConfig.ConditionPathExists = "/srv/restic/klaptop/config";
  };
}
