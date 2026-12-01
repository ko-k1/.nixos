{
  description = "koki's NixOS + Nix-on-Droid configuration";

  inputs = {
    # System tracks nixos-unstable (glibc >= 2.43). `nixpkgs-unstable`
    # follows it so existing `unstable.*` references keep working without
    # pulling a second nixpkgs revision.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    nixpkgs-unstable.follows = "nixpkgs";

    nix-on-droid = {
      url = "github:PickleHik3/nix-on-droid/launcher-nix";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sonora = {
      url = "github:sonorahq/sonora";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Single-maintainer flakes whose NixOS modules run at activation
    # (claude-desktop links into /usr, loads vhost_vsock, edits groups).
    # Update them on their own and read the upstream diff first:
    #   nix flake update claude-desktop helium-browser
    claude-desktop = {
      url = "github:nmcbride/claude-desktop-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium-browser = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Catppuccin ports as Home Manager options (used for Kvantum/Qt only;
    # app colours stay in home/koki/dotfiles).
    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    lazyvim = {
      url = "github:pfassina/lazyvim-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      lib = import ./lib { inherit inputs; };
      pkgs = lib.mkPkgs system;

      shell = name: import ./devshells/${name}.nix { inherit pkgs; };

      # nixpkgs-fmt is deprecated/archived; nixfmt is the official formatter.
      # The wrapper defaults bare `nix fmt` to all git-tracked *.nix files
      # (nixfmt >= 1.4 no longer accepts a bare invocation). Keep a separate
      # instance for aarch64 so `nix fmt` also works on Nix-on-Droid.
      mkFormatter =
        formatterPkgs:
        formatterPkgs.writeShellScriptBin "nixfmt" ''
          if [ "$#" -eq 0 ]; then
            # shellcheck disable=SC2207
            files=( $(git ls-files '*.nix' 2>/dev/null) )
            [ "''${#files[@]}" -eq 0 ] && files=( . )
            set -- "''${files[@]}"
          fi
          exec ${formatterPkgs.nixfmt}/bin/nixfmt "$@"
        '';
    in
    {
      nixosConfigurations = {
        h4ck1ng-h0st = lib.mkSystem {
          host = "h4ck1ng-h0st";
          home = "koki";
          inherit system;
        };
      };

      homeConfigurations = {
        koki = lib.mkHome {
          user = "koki";
          inherit system;
        };
      };

      # Android host. Nix-on-Droid has its own module system and Home
      # Manager integration; keep it out of nixosConfigurations.
      nixOnDroidConfigurations = {
        mobile = lib.mkNixOnDroid {
          host = "mobile/redmagic10pro";
          home = "koki";
          system = "aarch64-linux";
        };
      };

      devShells.${system} = {
        default = shell "default";
        all = shell "all";
        clang = shell "clang";
        cpp = shell "cpp";
        go = shell "go";
        node = shell "node";
        python = shell "python";
        rust = shell "rust";
      };

      overlays = {
        default = import ./overlays;
      };

      formatter = {
        x86_64-linux = mkFormatter pkgs;
        aarch64-linux = mkFormatter (lib.mkPkgs "aarch64-linux");
      };
    };
}
