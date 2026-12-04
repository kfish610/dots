{
  description = "kfish610's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    nixos-wsl.url = "github:nix-community/NixOS-WSL";
    nixos-wsl.inputs.nixpkgs.follows = "nixpkgs";

    stylix.url = "github:nix-community/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    dms.url = "github:duxlabs-dev/dux-shell";
    dms.inputs.nixpkgs.follows = "nixpkgs";

    dms-greeter.url = "github:duxlabs-dev/dux-greeter";
    dms-greeter.inputs.nixpkgs.follows = "nixpkgs";

    winapps.url = "github:winapps-org/winapps";
    winapps.inputs.nixpkgs.follows = "nixpkgs";

    nix-mineral.url = "github:nix-community/nix-mineral";
    nix-mineral.inputs.nixpkgs.follows = "nixpkgs";

    agenix.url = "github:ryantm/agenix";
    agenix.inputs.nixpkgs.follows = "nixpkgs";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    wonderdraft-deb = {
      url = "git+ssh://git@github.com/kfish610/wonderdraft-deb.git?lfs=1";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs,
      nixos-hardware,
      home-manager,
      nixos-wsl,
      stylix,
      dms,
      dms-greeter,
      winapps,
      nix-mineral,
      agenix,
      nix-index-database,
      wonderdraft-deb,
      ...
    }:
    let
      system = "x86_64-linux";
      mkHmModule = info: {
        home-manager.useUserPackages = true;
        home-manager.useGlobalPkgs = true;
        home-manager.backupFileExtension = "hm-bak";
        home-manager.sharedModules = [ nix-index-database.homeModules.nix-index ];

        # Loads default.nix, which then recursively
        # loads the contents of the home folder
        home-manager.users.kfish = import ./home;

        home-manager.extraSpecialArgs = {
          systemInfo = info;
          inherit agenix winapps wonderdraft-deb;
        };
      };

      mkSystem =
        {
          host,
          info ? [ ],
          modules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          modules = [
            host

            agenix.nixosModules.default
            home-manager.nixosModules.home-manager
            (mkHmModule info)
          ]
          ++ modules;
        };

      mkGuiSystem =
        {
          host,
          tag,
          modules ? [ ],
        }:
        mkSystem {
          inherit host;
          info = [
            "gui"
            "dev"
            tag
          ];
          modules = [
            stylix.nixosModules.stylix
            dms-greeter.nixosModules.default
            { home-manager.sharedModules = [ dms.homeModules.default ]; }
          ]
          ++ modules;
        };
    in
    {
      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;

      nixosConfigurations = {
        klaptop = mkGuiSystem {
          host = ./hosts/klaptop;
          tag = "laptop";
          modules = [ nixos-hardware.nixosModules.framework-intel-core-ultra-series3 ];
        };

        kdesktop = mkGuiSystem {
          host = ./hosts/kdesktop;
          tag = "desktop";
        };

        kserver = mkSystem {
          host = ./hosts/kserver;
          info = [ "server" ];
          modules = [ nix-mineral.nixosModules.nix-mineral ];
        };

        wsl = mkSystem {
          host = ./hosts/wsl.nix;
          info = [
            "wsl"
            "dev"
          ];
          modules = [ nixos-wsl.nixosModules.default ];
        };
      };
    };
}
