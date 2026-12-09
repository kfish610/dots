{ pkgs, ... }:

{
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  services.immich = {
    enable = true;
    host = "127.0.0.1";
    mediaLocation = "/srv/immich";
    accelerationDevices = [ "/dev/dri/renderD128" ];
  };

  services.immich-public-proxy = {
    enable = true;
    immichUrl = "http://127.0.0.1:2283";
    upload.enable = true;
  };

  # immich.nix only adjusts permissions on a custom mediaLocation; create it declaratively
  systemd.tmpfiles.rules = [ "d /srv/immich 0700 immich immich -" ];
}
