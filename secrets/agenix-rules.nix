let
  keys = import ./keys.nix;
in
{
  "anki.key.age".publicKeys = [
    keys.users.kdesktop
    keys.users.klaptop
  ];
}
