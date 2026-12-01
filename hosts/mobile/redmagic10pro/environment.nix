# Base userland shared by every role on the device. Nix-on-Droid already
# provides bash, coreutils, curl, gnused, less and nix; this adds the
# interactive/CLI baseline the rest of the config assumes.
{ pkgs, unstable, ... }:
{
  environment.packages = with pkgs; [
    zsh
    # Plain editor for $EDITOR/$VISUAL and the `v` alias; the LazyVim
    # config lives on the desktop and is not imported on mobile.
    neovim
    tmux
    htop
    tree
    rsync
    unzip
    zip
    jq
    ripgrep
    fd
    fzf
    bat
    eza
    zoxide
    ncurses
    which
    procps
    findutils
    diffutils
    gnugrep
    gnutar
    gzip
    xz

    # AI CLIs. Same set as the desktop (home/koki/packages.nix); they come
    # from `unstable` so the phone and the desktop track one package set.
    unstable.opencode
    unstable.claude-code
    unstable.codex

    # The shared shell aliases (`nxrb`/`rebuild`, `check`) call these.
    # The Android variants live next to the NixOS helpers in pkgs/scripts.nix.
    myScripts.nix-rebuild-mobile
    myScripts.nix-check-mobile
  ];

  environment.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    PAGER = "less";
    # Nothing in the bootstrap sets a locale, so glibc falls back to "C"
    # and UTF-8 prompts/box drawing break. C.UTF-8 is built into glibc.
    LANG = "C.UTF-8";
  };

  # Keep the shell greeting quiet; the desktop motd is not useful here.
  environment.motd = null;
}
