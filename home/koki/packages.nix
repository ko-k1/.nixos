# Everything installed into the user profile. System-level tools
# (vim, git, curl for rescue) live in modules/system/packages.nix instead.
# `unstable` comes from lib/helpers.nix extraSpecialArgs.
{
  config,
  pkgs,
  unstable,
  ...
}:
{
  home.packages = with pkgs; [
    # Shells. `dash` supplies a small POSIX sh implementation.
    bash
    dash
    zsh
    fish

    # Desktop environment helpers. swaylock comes from programs/swaylock.nix
    # (swaylock-effects: same `swaylock` binary, themed).
    swaybg
    awww
    (lib.hiPrio (
      writeShellScriptBin "wlogout" ''
        exec ${wlogout}/bin/wlogout -b 5 -T 394 -B 394 "$@"
      ''
    ))
    rofi
    fuzzel
    hyprshot
    hyprpaper
    nwg-dock-hyprland

    # Terminals. kitty/foot come from programs.* (programs/kitty.nix,
    # programs/foot.nix); the rest run stock or with verbatim dotfiles.
    alacritty
    wezterm
    ghostty

    # File explorer / archives / image viewer. Dolphin is the default GUI
    # file manager (MIME default, Hyprland SUPER+E, Yazi reveal) and is themed
    # in theme.nix; Thunar (with plugins) and the GVfs/UDisks2/Tumbler services
    # live in modules/desktop/file-manager.nix. The terminal file manager
    # (Yazi) is in programs/yazi.nix.
    kdePackages.dolphin
    file-roller
    kdePackages.ark
    loupe

    # Browsers. Firefox (system) and Helium (system module) are separate;
    # Tor Browser is a self-contained package, so it lives here as a user pkg.
    tor-browser

    # Social.
    equibop
    discord

    # Email.
    thunderbird

    # Audio / video.
    pavucontrol
    vlc
    mpv
    audacity
    easyeffects

    # Multimedia & creative.
    gimp
    krita
    blender
    shotcut
    handbrake
    obs-studio

    # Text editors (neovim via programs.neovim).
    sublime4
    vscode
    zed-editor

    # AI and local LLM things.
    lmstudio
    llama-cpp
    python313Packages.huggingface-hub

    # Pentesting.
    zenmap
    metasploit
    john
    hashcat
    hydra
    sqlmap
    gobuster
    nikto

    # Gaming.
    prismlauncher

    # Remote computing.
    parsec-bin

    # CLI and shell tools (starship/fzf/tmux come from programs.*).
    fetch
    fastfetch
    onefetch
    eza
    btop
    cava
    unstable.opencode
    unstable.claude-code
    unstable.codex
    # JS: bun is the package manager/runner (`bunx`, no npm). nodejs-slim is
    # only the `node` runtime (no npm/npx) for Claude Code plugin hooks: ECC's
    # hooks run `node -e`, which bun can't stand in for (argv layout differs).
    bun
    nodejs-slim
    # Language servers for Claude Code's LSP plugins outside devshells.
    # rust-analyzer is left to the rust devshell: it needs cargo/rustc,
    # which aren't global, so a global copy can't load any workspace.
    pyright
    typescript-language-server
    nvtopPackages.full
    p7zip
    gh
    openssl
    gnupg
    nmap
    uv
    jq
    ripgrep
    fd
    bat
    ncdu
    unzip
    zip
    which
    mercurial
    unrar
    netcat-openbsd
    tcpdump

    # Rebuild helpers from pkgs/scripts.nix.
    myScripts.nix-rebuild
    myScripts.nix-check

    # Desktop usability.
    polkit_gnome
    networkmanagerapplet
    flatpak
    xdg-user-dirs
    keepassxc
    evince
    libreoffice-fresh

    # GTK/Qt runtimes and desktop integration.
    gtk3
    gtk4
    qt5.qtbase
    qt6.qtbase

    # GTK/Qt theme, icons and cursor live in theme.nix; fonts in
    # modules/desktop/fonts.nix.
    openh264
    ffmpeg
  ];
}
