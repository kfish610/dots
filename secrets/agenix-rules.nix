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
  "wg-kserver.key.age".publicKeys = server;
  "wg-kdesktop.env.age".publicKeys = desktops;
  "wg-klaptop.env.age".publicKeys = desktops;
}
