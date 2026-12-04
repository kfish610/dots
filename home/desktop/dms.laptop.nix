{ ... }:

{
  programs.dank-material-shell.settings = {
    greeterEnableFprint = true;

    acLockTimeout = 300;
    acPostLockMonitorTimeout = 30;
    acSuspendTimeout = 1800;

    batteryLockTimeout = 300;
    batteryPostLockMonitorTimeout = 30;
    batterySuspendTimeout = 1800;
  };
}
