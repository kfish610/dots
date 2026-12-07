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
  "healthchecks.key.age".publicKeys = server;
  "porkbun.env.age".publicKeys = server;
  "restic.env.age".publicKeys = desktops;
  "restic.htpasswd.age".publicKeys = server;
  "restic.key.age".publicKeys = server;
  "syncthing.key.age".publicKeys = server;
  "restic-kdesktop.env.age".publicKeys = desktops;
  "wg-kserver.key.age".publicKeys = server;
  "wg-kdesktop.env.age".publicKeys = desktops;
  "wg-klaptop.env.age".publicKeys = desktops;
}
