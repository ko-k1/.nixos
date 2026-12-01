# RedMagic 10 Pro — Nix-on-Droid device profile (aarch64-linux Android).
#
# This is not a NixOS host: there is no hardware-configuration.nix, no
# systemd, and no root. Everything below is a Nix-on-Droid module. The
# Home Manager entrypoint is home/koki/mobile.nix.
{
  pkgs,
  ...
}:
{
  imports = [
    ./environment.nix
    ./development.nix
    ./security.nix
    ./services.nix
  ];

  system.stateVersion = "26.05";

  nix.extraOptions = ''
    experimental-features = nix-command flakes
  '';

  environment.etcBackupExtension = ".bak";

  time.timeZone = "Asia/Tokyo";

  # The shared shell config enables zsh; use it for login sessions too.
  user.shell = "${pkgs.zsh}/bin/zsh";

  # Android/termux-launcher integration (no root required).
  android-integration = {
    am.enable = true;
    termux-open.enable = true;
    termux-open-url.enable = true;
    termux-setup-storage.enable = true;
    termux-reload-settings.enable = true;
    termux-wake-lock.enable = true;
    termux-wake-unlock.enable = true;
    xdg-open.enable = true;
  };

  # Catppuccin Mocha, matching the desktop theme. The terminal app applies
  # these on the next `termux-reload-settings`.
  terminal.colors = {
    background = "#1e1e2e";
    foreground = "#cdd6f4";
    cursor = "#f5e0dc";
    color0 = "#45475a";
    color1 = "#f38ba8";
    color2 = "#a6e3a1";
    color3 = "#f9e2af";
    color4 = "#89b4fa";
    color5 = "#f5c2e7";
    color6 = "#94e2d5";
    color7 = "#bac2de";
    color8 = "#585b70";
    color9 = "#f38ba8";
    color10 = "#a6e3a1";
    color11 = "#f9e2af";
    color12 = "#89b4fa";
    color13 = "#f5c2e7";
    color14 = "#94e2d5";
    color15 = "#a6adc8";
  };
}
