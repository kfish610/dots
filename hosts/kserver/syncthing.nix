{ config, ... }:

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
        globalAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
      };
    };
  };

  networking.firewall.interfaces.enp0s13f0u2u3c2.allowedTCPPorts = [ 22000 ];
}
