{
  config,
  lib,
  pkgs,
  ...
}:
{
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  services.pulseaudio.enable = false;

  hardware.bluetooth.enable = true;

  environment.systemPackages = with pkgs; [
    blueman
    # `pw-jack` wrapper; services.pipewire.jack.enable is deprecated in 27.05.
    pipewire.jack
  ];
}
