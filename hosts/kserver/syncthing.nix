{ config, ... }:

let
  desktops = [
    "kdesktop"
    "klaptop"
  ];
  mkFolder =
    path: extra:
    {
      inherit path;
      devices = desktops;
      versioning.type = "staggered";
    }
    // extra;
in
{
  age.secrets.syncthing = {
    file = ../../secrets/syncthing.key.age;
    owner = "syncthing";
  };

  services.syncthing = {
    enable = true;
    guiPasswordFile = config.age.secrets.syncthing.path;
    settings = {
      gui.user = "kfish";
      options = {
        listenAddresses = [ "tcp://:22000" ];
        localAnnounceEnabled = false;
        globalAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
      };
      devices = {
        kdesktop.id = "LXCFX3L-LIRE7PO-IA3DVJD-RWSF5GJ-EUEW5OK-CQU6AMY-ZY67XGN-5GN63AZ";
        klaptop.id = "ZFAQKIC-LO54TGY-BPUQOPT-4JE5ZEP-T6TB2LQ-A2XQWCT-U4OEFYK-7MH7NQ3";
        kphone.id = "RUSDKDQ-6O3X6NL-UYT7OOY-C4XMUZK-J33E3RP-57IHFW7-JSNCAJW-HKC54AH";
      };
      folders = {
        Documents = mkFolder "~/Documents" { };
        Obsidian = mkFolder "~/Obsidian" {
          devices = desktops ++ [ "kphone" ];
          ignorePatterns = [
            ".obsidian/workspace*.json"
            ".git"
          ];
        };
        Music = mkFolder "~/Music" {
          devices = desktops ++ [ "kphone" ];
        };
        Wonderdraft = mkFolder "~/Wonderdraft" { };
      };
    };
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2.allowedTCPPorts = [ 22000 ];
}
