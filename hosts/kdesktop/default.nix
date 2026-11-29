{ pkgs, ... }:

{
  imports = [
    ./hardware.nix
    ../../modules/base.nix
    ../../modules/native.nix
    ../../modules/gui.nix
  ];

  networking.hostName = "kdesktop";

  boot.loader.systemd-boot.windows."11" = {
    efiDeviceHandle = "HD0b";
    sortKey = "0_windows";
  };

  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
    };
  };

  hardware.graphics.extraPackages = with pkgs; [ intel-compute-runtime ];

  # Lets pip/uv wheels (e.g. PyTorch XPU) use the Arc GPU through nix-ld.
  # The wheels don't ship the Level Zero loader or Intel's shader compiler.
  programs.nix-ld.libraries = with pkgs; [
    level-zero
    intel-graphics-compiler
  ];
  # The loader finds drivers by scanning LD_LIBRARY_PATH and system lib dirs
  # itself, so it never sees nix-ld's path; point it at the driver directly.
  environment.sessionVariables.ZE_ENABLE_ALT_DRIVERS = "${pkgs.intel-compute-runtime}/lib/libze_intel_gpu.so.1";
  # Wheel-bundled OpenCL loaders (used by oneDNN for XPU kernels) only search
  # /etc/OpenCL/vendors; NixOS keeps the ICD files under /run/opengl-driver.
  environment.etc."OpenCL/vendors".source = "/run/opengl-driver/etc/OpenCL/vendors";
}
