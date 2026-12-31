{
  description = "My desktop flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-wsl = {
      url = "github:nix-community/NixOS-WSL/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      sops-nix,
      disko,
      nixos-wsl,
      ...
    }@inputs:
    let
      username = "devin";

      mkHost =
        {
          host,
          system,
          extraModules ? [ ],
        }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs username host; };
          modules = [
            ./hosts/${host}/default.nix

            ./modules/core.nix
            ./modules/desktop
            ./modules/gaming
            ./modules/dev

            home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "backup";
                extraSpecialArgs = { inherit inputs username; };
                users.${username} = import ./home;
              };
            }
          ]
          ++ extraModules;
        };
    in
    {
      nixosConfigurations = {
        qemu-aarch64 = mkHost {
          host = "qemu-aarch64";
          system = "aarch64-linux";
          extraModules = [
            disko.nixosModules.disko
            ./hosts/qemu-aarch64/disko.nix
          ];
        };
        nemos = self.nixosConfigurations.qemu-aarch64;

        wsl = mkHost {
          host = "wsl";
          system = "x86_64-linux";
          extraModules = [ nixos-wsl.nixosModules.default ];
        };

        jemos = self.nixosConfigurations.wsl;
      };
    };
}
