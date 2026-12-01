{ pkgs, ... }:
{
  # NixOS helpers. The repo path is absolute so rebuilds work from any cwd;
  # the `nxrb` alias calls this script, so this is the only place it lives.
  nix-rebuild = pkgs.writeShellScriptBin "nix-rebuild" ''
    exec sudo nixos-rebuild switch --flake /home/koki/.nixos#h4ck1ng-h0st "$@"
  '';

  nix-check = pkgs.writeShellScriptBin "nix-check" ''
    exec nix flake check "$@"
  '';

  # Nix-on-Droid helpers. The binary names stay `nix-rebuild`/`nix-check`
  # so the shared shell aliases work on both platforms.
  nix-rebuild-mobile = pkgs.writeShellScriptBin "nix-rebuild" ''
    exec nix-on-droid switch --flake "$HOME/.nixos#mobile" "$@"
  '';

  nix-check-mobile = pkgs.writeShellScriptBin "nix-check" ''
    set -eu
    flake="$HOME/.nixos"
    nix flake check --impure --no-build "$flake" "$@"

    # `nix flake check` does not know the nixOnDroidConfigurations output,
    # so force the Android activation evaluation explicitly.
    nix eval --impure --raw \
      "$flake#nixOnDroidConfigurations.mobile.config.build.activationPackage.drvPath" \
      >/dev/null
    echo "nix-on-droid configuration evaluates"
  '';
}
