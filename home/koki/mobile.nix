# Mobile Home Manager entrypoint for Nix-on-Droid. Reuses the terminal-only
# parts of the desktop configuration; GUI modules (Hyprland, Niri, Waybar,
# terminal emulators, themes) stay out because Android supplies the terminal.
# Neovim is installed as a plain package by
# hosts/mobile/redmagic10pro/environment.nix; the LazyVim config is
# intentionally desktop-only.
{ ... }:
{
  imports = [
    ./git.nix
    ./shell.nix
    ./tmux.nix
    ./zsuggestion.nix
    ./programs/gnupg.nix
    ./programs/starship.nix
  ];

  # Shared opencode config (same file as the desktop). The desktop-only local
  # providers inside it are inert here; the hosted providers still work.
  xdg.configFile."opencode/opencode.jsonc".source = ./dotfiles/opencode/opencode.jsonc;

  # Nix-on-Droid has no systemd. Disable Home Manager's Linux default so it
  # does not write units or pull systemd/sd-switch into the activation closure.
  systemd.user.enable = false;

  home.stateVersion = "26.05";
}
