{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ./packages.nix
    ./theme.nix
    ./git.nix
    ./shell.nix
    ./tmux.nix
    ./hyprland.nix
    ./niri.nix
    ./waybar.nix
    ./zsuggestion.nix
    ./mutable.nix
    ./apps.nix
    ./programs/alacritty.nix
    ./programs/foot.nix
    ./programs/kitty.nix
    ./programs/wezterm.nix
    ./programs/starship.nix
    ./programs/yazi.nix
    ./programs/sonora.nix
    ./programs/swaylock.nix
    ./programs/gnupg.nix
    ./programs/nvim
  ];

  home.username = "koki";
  home.homeDirectory = "/home/koki";

  home.stateVersion = "26.05";
  # Track nixpkgs-unstable and Home Manager master independently; the
  # release-number mismatch warning is expected during branch transitions.
  home.enableNixpkgsReleaseCheck = false;
}
