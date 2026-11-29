{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Tools
    fastfetch
    jq
    ncdu
    nix-index
    unzip

    # Networking
    avahi
    dig
    traceroute
    tcptraceroute
    wget
  ];
}
