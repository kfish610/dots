{
  pkgs,
  wonderdraft-deb,
  ...
}:

{
  home.packages = with pkgs; [
    # Applications
    discord
    gimp
    godot_4
    gparted
    loupe
    obsidian
    rnote
    slack
    spotify
    termius
    zoom-us

    # Tools
    pciutils

    (wonderdraft.overrideAttrs {
      src = "${wonderdraft-deb}/Wonderdraft-1.1.8.2b-Linux64.deb";
    })
  ];
}
