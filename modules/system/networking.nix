{
  config,
  lib,
  pkgs,
  ...
}:
{
  # Interactive connections via nmcli/nmtui.
  networking.networkmanager.enable = true;

  services.resolved.enable = true;

  # Firewall on; per-service ports (sunshine) are opened by their own
  # modules via `openFirewall`. LM Studio's local API (port 1234) is served
  # by a user process, so its port is opened here together with ssh.
  networking.firewall.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 1234 ];
}
