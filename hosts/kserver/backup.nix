{ config, ... }:

let
  retentionOpts = [
    "--keep-within-daily 7d"
    "--keep-within-weekly 1m"
    "--keep-within-monthly 1y"
  ];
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
        "/srv/immich/thumbs"
        "/srv/immich/encoded-video"
      ];
      pruneOpts = retentionOpts;
      checkOpts = [ "--read-data-subset=5%" ];
      timerConfig = {
        OnCalendar = "04:00";
        Persistent = true;
      };
    };

    # Clients are append-only, so kserver runs prune/check locally each week
    clients = {
      repository = "/srv/restic";
      passwordFile = config.age.secrets.restic-key.path;
      user = "restic";
      pruneOpts = retentionOpts;
      checkOpts = [ "--read-data-subset=5%" ];
      timerConfig = {
        OnCalendar = "Sun 05:00";
        Persistent = true;
      };
    };
  };

  systemd.services = {
    # Mount /mnt/backup before backing up and fail cleanly if the USB HDD is unplugged
    restic-backups-kserver.unitConfig.RequiresMountsFor = [ "/mnt/backup" ];
    restic-backups-clients.unitConfig.ConditionPathExists = "/srv/restic/config";
  };
}
