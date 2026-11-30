{
  config,
  osConfig,
  pkgs,
  ...
}:

{
  # Stylix's Anki target uses base07 for subtle borders and highlights, which is bright on a dark palette
  stylix.targets.anki.colors.override.withHashtag.base07 =
    config.lib.stylix.colors.withHashtag.base00;

  programs.anki = {
    enable = true;
    theme = "followSystem";

    addons = with pkgs.ankiAddons; [
      review-heatmap
    ];

    profiles.Kevin = {
      default = true;
      sync = {
        username = "kfish610@gmail.com";
        keyFile = osConfig.age.secrets.anki-key.path;
      };
    };
  };
}
