{
  agenix,
  pkgs,
  ...
}:

{
  programs.nix-index.enable = true;

  home.packages = with pkgs; [
    # Tools
    agenix.packages.${pkgs.stdenv.hostPlatform.system}.default
    fastfetch
    jq
    ncdu
    unzip

    # Networking
    avahi
    dig
    traceroute
    tcptraceroute
    wget
  ];
}
