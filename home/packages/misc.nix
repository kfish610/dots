{
  agenix,
  pkgs,
  ...
}:

{
  home.packages = with pkgs; [
    # Tools
    agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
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
