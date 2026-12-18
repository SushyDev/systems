{
  description = "My systems";

  inputs = {
    # The devos pool host (the caf user and its PostgreSQL) for pc, pulsar and quasar, at devos commit
    # 3b8121e8. Over ssh rather than pulsar's checkout, which quasar cannot read. It keeps its own
    # nixpkgs pin on purpose, so caf's toolchain matches devenv's store paths.
    devos-host.url = "git+ssh://git@github.com/Bentix-Software/bentix_devos?dir=nix/host&ref=main&rev=3b8121e88cdbfa05db79607b3025943a4e3bfc68";

    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "github:determinatesystems/determinate/main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };


    sops-nix = {
      url = "git+https://github.com/Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-darwin-apps = {
      #url = "path:/Users/sushy/Documents/Projects/nix-darwin-apps";
      url = "github:sushydev/nix-darwin-apps?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-plist-manager = {
      #url = "path:/Users/sushy/Documents/Projects/nix-plist-manager";
      url = "github:sushydev/nix-plist-manager?ref=main";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixos-sheng = {
      url = "github:sushydev/nixos-sheng?ref=feature/updates";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    learnharness = {
      url = "path:/Users/sushy/Documents/Projects/learnharness-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Tracks upstream Claude Code releases directly (nixpkgs lags behind) and
    # bundles its own node. nixpkgs is deliberately NOT followed here: the
    # upstream cachix cache only has hits for the flake's own pinned nixpkgs.
    claude-code = {
      url = "github:sadjow/claude-code-nix";
    };

    dotfiles = {
      #url = "path:/Users/sushy/Documents/Projects/dotfiles";
      url = "https://github.com/sushydev/dotfiles";
      type = "git";
      ref = "main";
      submodules = true;
    };

    # The Bentix development OS: its NixOS module, from its main checkout on pulsar.
    devos.url = "git+file:///home/sushy/.local/share/bentix_devos/agents/checkouts/bentix_devos";

  };

  outputs =
    {
      self,
      nixpkgs,
      nix-darwin,
      nixos-sheng,
      ...
    }@inputs:
    let
      specialArgs = { inherit inputs; };
      macPlatform = "aarch64-darwin";

      traitLib = import ./lib/traits { inherit (nixpkgs) lib; };
      traits = import ./modules/traits { inherit (nixpkgs) lib; };
      forEachSystem = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      shengImageScript = nixpkgs.legacyPackages.${macPlatform}.writeShellApplication {
        name = "sheng-image";
        runtimeInputs = with nixpkgs.legacyPackages.${macPlatform}; [
          coreutils
          gnutar
        ];
        text = builtins.readFile ./scripts/sheng-image;
      };
    in
    {
      nixosConfigurations = {
        pc = nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            inputs.devos-host.nixosModules.devos-host
            ./hosts/pc/configuration.nix
          ];
        };

        pulsar = nixpkgs.lib.nixosSystem {
          inherit specialArgs;
          modules = [
            inputs.devos-host.nixosModules.devos-host
            ./hosts/pulsar/configuration.nix
          ];
        };

        # Xiaomi Pad 6S Pro. shengSystem pins aarch64-linux, adds the sheng overlay,
        # allows the unfree firmware blobs and imports nixos-sheng's own modules.
        sheng = nixos-sheng.lib.shengSystem {
          inherit specialArgs;
          modules = [ ./hosts/sheng/configuration.nix ];
        };
      };

      darwinConfigurations.quasar = nix-darwin.lib.darwinSystem {
        inherit specialArgs;
        modules = [ ./hosts/quasar/configuration.nix ];
      };

      # The rootfs image itself. Only buildable on an aarch64-linux builder;
      # from this Mac use `nix run .#sheng`, which drives the container.
      packages.aarch64-linux.sheng = self.nixosConfigurations.sheng.config.system.build.shengImage;

      # U-Boot, straight from nixos-sheng -- it takes nothing from any host
      # config, so it is re-exported rather than rebuilt here.
      packages.aarch64-linux.sheng-u-boot = nixos-sheng.packages.aarch64-linux.u-boot;

      apps.${macPlatform} = {
        sheng = {
          type = "app";
          program = nixpkgs.lib.getExe shengImageScript;
        };
        traits = traitLib.mkTraitsApp {
          pkgs = nixpkgs.legacyPackages.${macPlatform};
          configurations = self.nixosConfigurations // self.darwinConfigurations;
        };
      }
      // nixos-sheng.apps.${macPlatform};

      checks = forEachSystem (
        system:
        traitLib.mkChecks {
          inherit traits specialArgs;
          pkgs = nixpkgs.legacyPackages.${system};
          nixos = {
            evaluate = nixpkgs.lib.nixosSystem;
            homeManager = traits.useHomeManager;
            hostPlatform = "x86_64-linux";
          };
          darwin = {
            evaluate = nix-darwin.lib.darwinSystem;
            homeManager = traits.useHomeManager;
            hostPlatform = macPlatform;
          };
        }
      );
    };
}
