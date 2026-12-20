{ pkgs, ... }:

{
  home.packages = with pkgs; [
    nvtop
    clinfo
  ];
}
