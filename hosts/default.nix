inputs:
let
  mkNixosSystem =
    {
      system,
      hostname,
      username,
      modules,
      homeModules,
    }:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      modules = modules ++ [
        inputs.home-manager.nixosModules.home-manager
        {
          home-manager = {
            # HM 側の nixpkgs.config (allowUnfree, permittedInsecurePackages) を使うため
            useGlobalPkgs = false;
            useUserPackages = true;
            extraSpecialArgs = {
              inherit inputs;
            };
            backupFileExtension = "hm-bak";
            users.${username} = {
              imports = homeModules;
              home.stateVersion = "22.11";
            };
          };
        }
      ];
      specialArgs = {
        inherit inputs hostname username;
      };
    };

  mkHomeManagerConfiguration =
    {
      system,
      username,
      modules,
    }:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
        };
      };
      extraSpecialArgs = {
        inherit inputs;
      };
      modules = modules ++ [
        {
          home = {
            inherit username;
            homeDirectory = "/home/${username}";
            stateVersion = "22.11";
          };
          programs.home-manager.enable = true;
        }
      ];
    };
in
{
  nixos = {
    "x13" = mkNixosSystem {
      system = "x86_64-linux";
      hostname = "x13";
      username = "bl";
      modules = [
        ./x13/nixos.nix
      ];
      homeModules = [
        ./x13/home-manager.nix
      ];
    };
    "hlab" = mkNixosSystem {
      system = "x86_64-linux";
      hostname = "hlab";
      username = "bl";
      modules = [
        ./hlab/nixos.nix
      ];
      homeModules = [
        ./hlab/home-manager.nix
      ];
    };
    "hvm" = mkNixosSystem {
      system = "x86_64-linux";
      hostname = "home-vm";
      username = "bl";
      modules = [
        ./hvm/nixos.nix
      ];
      homeModules = [
        ./hvm/home-manager.nix
      ];
    };
  };

  home-manager = {
    "bl@vim" = mkHomeManagerConfiguration {
      system = "x86_64-linux";
      username = "bl";
      homeDirectory = "/home/bl";
      modules = [
        ./vim/home-manager.nix
      ];
    };
  };
}
