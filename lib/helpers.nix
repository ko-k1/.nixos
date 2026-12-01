{
  inputs,
}:
let
  inherit (inputs)
    nixpkgs
    nixpkgs-unstable
    home-manager
    nix-on-droid
    sonora
    catppuccin
    claude-desktop
    helium-browser
    lazyvim
    ;

  # Single source of nixpkgs config for every pkgs instance (NixOS module
  # path, standalone home-manager, flake devShells/formatter).
  nixpkgsConfig = {
    allowUnfree = true;
    permittedInsecurePackages = [
      "openssl-1.1.1w"
    ];
  };

  overlays = [ (import ../overlays) ];

  # Shared Home Manager wiring for the NixOS module and the Nix-on-Droid
  # integration. Platform-specific settings (users/config, sharedModules)
  # are added on top.
  homeManagerCommon = {
    useGlobalPkgs = true;
    useUserPackages = true;
    # Move conflicting unmanaged files to *.backup instead of failing the
    # whole switch.
    backupFileExtension = "backup";
  };

  mkUnstable =
    system:
    import nixpkgs-unstable {
      inherit system;
      config.allowUnfree = true;
    };

  mkPkgsWithOverlays =
    system: extraOverlays:
    import nixpkgs {
      inherit system;
      overlays = overlays ++ extraOverlays;
      config = nixpkgsConfig;
    };

  mkPkgs = system: mkPkgsWithOverlays system [ ];
in
{
  inherit mkPkgs;

  mkSystem =
    {
      host,
      home,
      system ? "x86_64-linux",
      user ? "koki",
      extraModules ? [ ],
      extraSpecialArgs ? { },
    }:
    let
      unstable = mkUnstable system;
    in
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs unstable;
      }
      // extraSpecialArgs;
      modules = [
        {
          nixpkgs.overlays = overlays;
          nixpkgs.config = nixpkgsConfig;
        }
        (../hosts/${host}/default.nix)
        claude-desktop.nixosModules.default
        helium-browser.nixosModules.default
        home-manager.nixosModules.home-manager
        {
          home-manager = homeManagerCommon // {
            sharedModules = [
              sonora.homeManagerModules.default
              catppuccin.homeModules.catppuccin
              lazyvim.homeManagerModules.default
            ];
            users.${user} = import (../home/${home}/default.nix);
            extraSpecialArgs = {
              inherit unstable lazyvim;
            }
            // extraSpecialArgs;
          };
        }
      ]
      ++ extraModules;
    };

  mkHome =
    {
      user,
      system ? "x86_64-linux",
      extraModules ? [ ],
      extraSpecialArgs ? { },
    }:
    let
      unstable = mkUnstable system;
    in
    home-manager.lib.homeManagerConfiguration {
      pkgs = mkPkgs system;
      extraSpecialArgs = {
        inherit unstable lazyvim;
      }
      // extraSpecialArgs;
      modules = [
        sonora.homeManagerModules.default
        catppuccin.homeModules.catppuccin
        lazyvim.homeManagerModules.default
        (../home/${user}/default.nix)
      ]
      ++ extraModules;
    };

  # Nix-on-Droid is not NixOS: it has its own module system and a single
  # Home Manager integration point. Keep it separate from mkSystem so the
  # NixOS outputs never see nix-on-droid-only options.
  mkNixOnDroid =
    {
      host,
      home,
      system ? "aarch64-linux",
      extraModules ? [ ],
      extraSpecialArgs ? { },
    }:
    let
      unstable = mkUnstable system;
      pkgs = mkPkgsWithOverlays system [ nix-on-droid.overlays.default ];
    in
    nix-on-droid.lib.nixOnDroidConfiguration {
      inherit pkgs;
      extraSpecialArgs = {
        inherit inputs unstable;
      }
      // extraSpecialArgs;
      modules = [
        (../hosts/${host}/default.nix)
        {
          home-manager = homeManagerCommon // {
            config = import (../home/${home}/mobile.nix);
            extraSpecialArgs = {
              inherit unstable;
            }
            // extraSpecialArgs;
          };
        }
      ]
      ++ extraModules;
    };
}
