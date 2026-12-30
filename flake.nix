{
  description = "Nix for macOS configuration";

  inputs = {
    nixpkgs = {
      url = "github:nixos/nixpkgs/nixpkgs-unstable";
    };
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    homebrew = {
      url = "github:zhaofengli-wip/nix-homebrew";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      darwin,
      ...
    }:
    let
      mkUser =
        homeRoot:
        let
          name = "paul";
        in
        {
          inherit name;
          fullName = "Paul McBride";
          email = "hello@paulmcbride.com";
          homeDirectory = "${homeRoot}/${name}";
        };
    in
    {
      packages = nixpkgs.lib.genAttrs [ "aarch64-darwin" "x86_64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        {
          nix-check = pkgs.writeShellApplication {
            name = "nix-check";
            runtimeInputs = with pkgs; [
              bash
              git
              jq
              nixfmt
              statix
              deadnix
              shellcheck
            ];
            text = builtins.readFile ./scripts/nix-check.sh;
          };
        }
        // nixpkgs.lib.optionalAttrs (system == "x86_64-linux") {
          lichii = pkgs.callPackage ./pkgs/lichii.nix { };
        }
      );

      nixosConfigurations = {
        "argon" = nixpkgs.lib.nixosSystem {
          specialArgs = inputs // {
            user = mkUser "/home";
          };
          system = "x86_64-linux";
          modules = [ ./hosts/argon ];
        };
      };

      darwinConfigurations = {
        "carbon" = darwin.lib.darwinSystem {
          specialArgs = inputs // {
            user = mkUser "/Users";
          };
          system = "aarch64-darwin";
          modules = [ ./hosts/carbon ];
        };

        "neon" = darwin.lib.darwinSystem {
          specialArgs = inputs // {
            user = mkUser "/Users";
          };
          system = "aarch64-darwin";
          modules = [ ./hosts/neon ];
        };
      };

      checks = {
        x86_64-linux = {
          argon = self.nixosConfigurations.argon.config.system.build.toplevel;
        };

        aarch64-darwin = {
          carbon = self.darwinConfigurations.carbon.system;
          neon = self.darwinConfigurations.neon.system;
        };
      };
    };
}
