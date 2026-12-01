{
  pkgs,
  config,
  lib,
  ...
}:

let
  inherit (config.lib.session) lock monitors;
in
{
  services.swayidle.timeouts = [
    {
      timeout = 300;
      command = "${lock} -f";
    }
    {
      timeout = 330;
      command = monitors.off;
      resumeCommand = monitors.on;
    }
    {
      timeout = 1800;
      command = "${lib.getExe' pkgs.systemd "systemctl"} suspend";
    }
  ];
}
