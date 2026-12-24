# ko-k1/zsuggestion: nvim-style bordered suggestion popup for Zsh.
# Pinned to an exact commit so upstream pushes don't break builds; the
# vendored crates come from that commit's own Cargo.lock via cargoHash.
{
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage {
  pname = "zsuggestion";
  version = "unstable-2026-12-24";
  src = fetchFromGitHub {
    owner = "ko-k1";
    repo = "zsuggestion";
    rev = "46aa67619b2cc5bc2e6f95f1f9a3227fc93041d1";
    sha256 = "sha256-C3E4Crz8doZxBmH3hFMsY26xDI+FzEXzcb5xHeCvmoY=";
  };
  cargoHash = "sha256-q21zNkkwJa2JnwxnVr8KmpBIcC/DNpnboZGSwv7moJ4=";
  # Nixpkgs 27.05's cargo hook force-selects system libraries (e.g.
  # LIBSQLITE3_SYS_USE_PKG_CONFIG=1). Let rusqlite's Cargo `bundled` feature
  # build its own SQLite instead, matching the crate's Cargo.toml.
  dontCargoUseSystemLibs = true;
  doCheck = false;
}
