{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # Applications
    google-chrome
    nautilus
    ollama
    llama-cpp-vulkan

    # Tools
    graphviz
    imagemagick
    pandoc
    xidel
  ];
}
