# GUI file-manager stack. Dolphin is the default file manager (installed from
# home/koki/packages.nix; MIME default, Hyprland SUPER+E binding and Yazi
# reveal target). Thunar stays installed with plugins as the GTK fallback,
# plus the system services the file managers depend on.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.thunar = {
    enable = true;
    # `plugins` is the current name for the old `thunarPlugins` option. The
    # module wraps the Thunar package with these and installs it system-wide.
    plugins = with pkgs; [
      thunar-archive-plugin # Extract/compress from the context menu.
      thunar-volman # Mount/unmount removable drives automatically.
      thunar-media-tags-plugin # Edit audio/video tags.
    ];
  };

  # GVfs: trash, network shares (SFTP/SMB), MTP phones, gphoto cameras.
  # It also pulls in udisks2 and fuse for userspace mounts.
  services.gvfs.enable = true;

  # Removable-media handling behind Thunar/udisks (explicit for clarity;
  # services.gvfs already enables it).
  services.udisks2.enable = true;

  # Tumbler: thumbnails for images, video and PDFs in Thunar.
  services.tumbler.enable = true;
}
