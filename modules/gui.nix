{
  config,
  lib,
  pkgs,
  ...
}:

let
  mkWgProfile =
    {
      id,
      allowedIps,
      autoconnect ? false,
      routeMetric ? null,
    }:
    {
      connection = {
        inherit id autoconnect;
        type = "wireguard";
        interface-name = "wg0";
        # WireGuard already encrypts traffic; avoids DoT SNI mismatch on 192.168.4.100
        dns-over-tls = 0;
      };
      wireguard.private-key = "$WG_PRIVATE_KEY";
      "wireguard-peer.I4FwDqe5RGqX5ZnmpwZwChMX9+rNEQUXR0FCrqfrjwg=" = {
        endpoint = "vpn.kfish.dev:51820";
        allowed-ips = allowedIps;
      };
      ipv4 = {
        method = "manual";
        dns = "192.168.4.100;";
        dns-search = "~kfish.dev;";
        address1 =
          {
            kdesktop = "10.100.0.50/24";
            klaptop = "10.100.0.25/24";
          }
          .${config.networking.hostName};
      }
      // lib.optionalAttrs (routeMetric != null) {
        route-metric = routeMetric;
      };
      ipv6.method = "disabled";
    };
in
{
  imports = [ ./stylix ];

  boot.plymouth.enable = true;
  boot.consoleLogLevel = 3;

  boot.loader.limine = {
    enable = true;
    secureBoot = {
      enable = true;
      autoGenerateKeys = true;
    };
    extraConfig = ''
      firmware_logo: yes
    '';
    extraEntries = ''
      /Windows 11
        protocol: efi_boot_entry
        entry: Windows Boot Manager
    '';
  };

  # Use networkmanager for networking
  networking.networkmanager = {
    enable = true;
    plugins = [ pkgs.networkmanager-openconnect ];
    dns = "systemd-resolved";

    ensureProfiles = {
      environmentFiles = [ config.age.secrets.wg-client.path ];
      profiles = {
        kserver = mkWgProfile {
          id = "kserver";
          allowedIps = "10.100.0.0/24;192.168.4.0/22;";
          autoconnect = config.networking.hostName == "klaptop";
          # Stay above Wi-Fi (600) so wg0's 192.168.4.0/22 route never hijacks home LAN
          routeMetric = 700;
        };
        kserver-all = mkWgProfile {
          id = "kserver-all";
          allowedIps = "0.0.0.0/0;";
        };
      };
    };
  };

  # Enable Bluetooth
  hardware.bluetooth.enable = true;

  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      vpl-gpu-rt
    ];
  };

  programs.nix-ld.libraries = with pkgs; [ vulkan-loader ];

  # Use Pipewire for audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Misc. services
  services.gvfs.enable = true;
  services.printing.enable = true;
  services.earlyoom.enableNotifications = true;

  # Programs that have to be enabled in the system config to work properly
  programs = {
    # Session-level plumbing: niri-session for greetd, xdg portals, polkit,
    # dconf, pam.services.swaylock, gnome-keyring, XDG autostart.
    # Actual niri configuration lives in home/desktop/niri.gui.nix.
    niri.enable = true;

    dms-greeter = {
      enable = true;
      compositor.name = "niri";
      configHome = "/home/kfish";
    };

    wireshark = {
      enable = true;
      package = pkgs.wireshark; # Default is wireshark-cli, we want the GUI
    };

    ssh = {
      enableAskPassword = true;
      askPassword = lib.getExe config.home-manager.users.kfish.lib.bitwarden.askpass;
    };
  };

  # Use askpass even when ssh has a terminal, so Bitwarden fills in passwords
  environment.variables.SSH_ASKPASS_REQUIRE = "prefer";

  # System-wide since polkit only loads Bitwarden's unlock policy from here
  environment.systemPackages = [ pkgs.bitwarden-desktop ];

  # Synchronized unlock (browser follows the desktop app) needs 2026.11
  nixpkgs.overlays = [
    (final: prev: {
      bitwarden-desktop =
        lib.warnIfNot (lib.versionOlder prev.bitwarden-desktop.version "2026.11.0")
          "nixpkgs has bitwarden-desktop ${prev.bitwarden-desktop.version}; drop the override in modules/gui.nix"
          prev.bitwarden-desktop.overrideAttrs
          (
            finalAttrs: old: {
              version = "2026.11.0";
              src = old.src.override {
                tag = "desktop-v${finalAttrs.version}";
                hash = "sha256-l/YdVJveeQC0dNCCzeM5ns19QKyOcSohUgA2RNP/VMU=";
              };
              # buildNpmPackage and the package bake these from their own args
              npmDeps = final.fetchNpmDeps {
                inherit (finalAttrs) src patches postPatch;
                name = "${finalAttrs.pname}-${finalAttrs.version}-npm-deps";
                hash = "sha256-I+8QA5r2cDhmGg8YxNmVurhyVU8vCwU4qXTDg4VelRQ=";
                fetcherVersion = 2;
              };
              cargoDeps = final.rustPlatform.fetchCargoVendor {
                inherit (finalAttrs)
                  pname
                  version
                  src
                  cargoRoot
                  patches
                  ;
                hash = "sha256-fUMCzkAUCiCdH0FdiyEQZIvcHJUGPv1YASwLOHEwN4E=";
              };
              # nixpkgs' zbus test skip, after upstream renamed password::password
              checkFlags = old.checkFlags ++ [ "--skip=password::os::tests" ];
            }
          );
    })

    # Mesa 26.3+ ANV enables Xe2 CCS buffer compression globally, corrupting
    # Discord's Vulkan-exported linear NV12 DMA-BUFs read by intel-media-driver
    # (green video on both AV1 and H.264). Scoping noccs to Discord fixes video
    # while keeping hardware encode and Niri PipeWire DMA-BUF screenshare working.
    (_: prev: {
      discord = prev.discord.overrideAttrs (old: {
        nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ prev.makeWrapper ];
        buildCommand = old.buildCommand + ''
          wrapProgram $out/bin/Discord --set INTEL_DEBUG noccs
        '';
      });
    })
  ];

  # Docker setup
  virtualisation.docker.enable = true;

  age.secrets = {
    anki-key = {
      file = ../secrets/anki.key.age;
      owner = "kfish";
    };
    restic-key.file = ../secrets/restic.key.age;
    restic-env.file = ../secrets/restic.env.age;
    wg-client.file = ../secrets/wg-${config.networking.hostName}.env.age;
  };

  # Push encrypted /home backups to kserver's append-only REST server (server prunes locally)
  services.restic.backups.kserver = {
    initialize = true;
    passwordFile = config.age.secrets.restic-key.path;
    environmentFile = config.age.secrets.restic-env.path;
    paths = [ "/home/kfish" ];
    extraBackupArgs = [
      "--exclude-caches"
      "--one-file-system"
      "--retry-lock=15m"
    ];
    exclude = [
      "/home/kfish/.cache"
      "/home/kfish/.local/share/Trash"
      ".venv"
      "node_modules"
      ".lake"
      "*.iso"
    ];
  };

  services.syncthing =
    let
      mkFolder =
        path: extra:
        {
          inherit path;
          devices = [ "kserver" ];
        }
        // extra;
    in
    {
      enable = true;
      user = "kfish";
      group = "users";
      dataDir = "/home/kfish";
      settings = {
        options = {
          listenAddresses = [ ];
          localAnnounceEnabled = false;
          globalAnnounceEnabled = false;
          relaysEnabled = false;
          natEnabled = false;
        };
        devices.kserver = {
          id = "NNRJ3O2-LKIX7XI-Z2QIF34-IARJASM-XBM43NK-3HT4ABB-55FTJXD-MSD2RAU";
          addresses = [ "tcp://sync.kfish.dev" ];
        };
        folders = {
          Documents = mkFolder "~/Documents/Synced" { };
          Obsidian = mkFolder "~/Documents/Obsidian" {
            ignorePatterns = [
              ".obsidian/workspace*.json"
              ".git"
            ];
          };
          Music = mkFolder "~/Music" { };
          Wonderdraft = mkFolder "~/.local/share/Wonderdraft" { };
        };
      };
    };

  users.users.kfish.extraGroups = [
    "networkmanager"
    "docker"
    "wireshark"
  ];
}
