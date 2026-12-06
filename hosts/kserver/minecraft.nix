{ pkgs, ... }:

{
  services.minecraft-server = {
    enable = true;
    eula = true;
    openFirewall = true;
    dataDir = "/srv/minecraft";
    jvmOpts = "-Xms8G -Xmx8G";
    # NeoForge launches via @user_jvm_args.txt and @unix_args.txt instead of -jar server.jar
    package = pkgs.writeShellScriptBin "minecraft-server" ''
      args=(libraries/net/neoforged/neoforge/*/unix_args.txt)
      exec ${pkgs.jdk21_headless}/bin/java @user_jvm_args.txt "$@" "@''${args[0]}" nogui
    '';
  };

  # Skip startup until the FTB modpack installer populates /srv/minecraft/libraries
  systemd.services.minecraft-server.unitConfig.ConditionPathExists = "/srv/minecraft/libraries";

  # Allow kfish to write console commands to /run/minecraft-server.stdin
  users.users.kfish.extraGroups = [ "minecraft" ];
}
