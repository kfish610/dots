let
  keys = import ./keys.nix;
  desktops = [
    keys.users.kdesktop
    keys.users.klaptop
  ];
  server = desktops ++ [ keys.hosts.kserver ];
in
{
  "anki.key.age".publicKeys = desktops;
  "ddclient.conf.age".publicKeys = server;
  "healthchecks.key.age".publicKeys = server;
  "restic.htpasswd.age".publicKeys = server;
  "restic.key.age".publicKeys = server;
  "restic-kdesktop.env.age".publicKeys = desktops;
  "restic-klaptop.env.age".publicKeys = desktops;
  "wg-kserver.key.age".publicKeys = server;
  "wg-kdesktop.env.age".publicKeys = desktops;
  "wg-klaptop.env.age".publicKeys = desktops;
}
