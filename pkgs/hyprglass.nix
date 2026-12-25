{
  lib,
  fetchFromGitHub,
  mkHyprlandPlugin,
  hyprland,
  wayland-scanner,
}:

mkHyprlandPlugin (finalAttrs: {
  pluginName = "hyprglass";
  version = "1.3.0";

  # Build against the running Hyprland to avoid ABI mismatch.
  hyprland = hyprland;

  # v1.x generates the hyprglass-item-v1 protocol and embeds the helper
  # library in hyprglass.so at build time.
  nativeBuildInputs = [ wayland-scanner ];

  src = fetchFromGitHub {
    owner = "hyprnux";
    repo = "hyprglass";
    rev = "11c0dd6a3f8ce7ecfb22471a67931244b24ce367"; # v1.3.0, Hyprland 0.57.2
    hash = "sha256-io8Tm/A4i+tY7ayospLF2LNRbu+k1BP/E/YE76xaXEs=";
  };

  env.HYPRGLASS_VERSION = finalAttrs.version;

  # Makefile project (no cmake); pkg-config is auto-added by mkHyprlandPlugin.
  # No 'make install' target upstream, so install the .so manually to the
  # path home-manager expects: $out/lib/lib<pluginName>.so
  installPhase = ''
    runHook preInstall
    mkdir -p $out/lib
    cp hyprglass.so $out/lib/libhyprglass.so
    runHook postInstall
  '';

  meta = {
    description = "Liquid Glass (blur, refraction, chromatic aberration) plugin for Hyprland";
    homepage = "https://github.com/hyprnux/hyprglass";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
})
