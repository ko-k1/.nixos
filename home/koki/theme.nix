# Catppuccin Mocha (Blue accent) desktop theme: GTK 3/4, Qt 5/6 (Kvantum),
# KDE apps, icons, cursor and Yazi. App colours (rofi, btop, ...) stay in
# dotfiles/ and use the same flavor; terminals keep their black backgrounds.
{
  config,
  lib,
  pkgs,
  ...
}:
let
  flavor = "mocha";
  accent = "blue";
  kdeColorScheme = "Catppuccin${lib.toSentenceCase flavor}${lib.toSentenceCase accent}";
in
{
  fonts.fontconfig.enable = true;

  # catppuccin/nix: only the ports listed here, never auto-enrolled, so it
  # does not touch configs managed from dotfiles/.
  catppuccin = {
    enable = true;
    autoEnable = false;
    inherit flavor accent;
    kvantum.enable = true;
    # Papirus-Dark with Catppuccin-coloured folders (sets gtk.iconTheme).
    gtk.icon.enable = true;
    # Yazi theme.toml; programs/yazi.nix owns the rest of its config.
    yazi.enable = true;
  };

  gtk = {
    enable = true;
    colorScheme = "dark";
    theme = {
      name = "catppuccin-${flavor}-${accent}-standard";
      package = pkgs.catppuccin-gtk.override {
        variant = flavor;
        accents = [ accent ];
      };
    };
    # Not inherited from gtk.theme for GTK4; this makes HM write
    # gtk-4.0/gtk.css importing the theme (libadwaita ignores the name).
    gtk4.theme = config.gtk.theme;
  };

  # libadwaita / GTK4 apps and the portal read the dark preference from
  # dconf, not from gtk-theme-name (programs.dconf is enabled system-side).
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = "prefer-dark";
    gtk-theme = config.gtk.theme.name;
    icon-theme = config.gtk.iconTheme.name;
    cursor-theme = config.home.pointerCursor.name;
    cursor-size = config.home.pointerCursor.size;
  };

  home.pointerCursor = {
    enable = true;
    name = "Bibata-Modern-Ice";
    package = pkgs.bibata-cursor-themes;
    size = 24;
    x11.enable = true;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  # KDE apps (Dolphin) ignore the GTK palette and read KColorScheme +
  # KIconLoader from kdeglobals instead. Install the Catppuccin colour scheme
  # and make KDE use the dark Papirus icons and Kvantum widget style.
  home.packages = [
    (pkgs.catppuccin-kde.override {
      flavour = [ flavor ];
      accents = [ accent ];
    })
  ];

  qt.kde.settings = {
    kdeglobals = {
      General.ColorScheme = kdeColorScheme;
      Icons.Theme = config.gtk.iconTheme.name;
      KDE.widgetStyle = "kvantum";
    };
    # Dolphin's KColorSchemeManager reads its own dolphinrc, not kdeglobals;
    # without this it falls back to the automatic (Breeze) scheme.
    dolphinrc.UiSettings.ColorScheme = kdeColorScheme;
  };

  # The KDE platform theme applies kdeglobals (palette, icons, widgetStyle)
  # to Dolphin and every other Qt/KDE app; Kvantum still paints the widgets.
  # Installing kio + plasma-integration is enough, without systemsettings.
  qt = {
    enable = true;
    platformTheme = {
      name = "kde";
      package = with pkgs.kdePackages; [
        kio
        plasma-integration
      ];
    };
    style.name = "kvantum";
  };

  home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    TERMINAL = "kitty";
  };
}
