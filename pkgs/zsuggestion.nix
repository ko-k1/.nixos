# ko-k1/zsuggestion: nvim-style bordered suggestion popup for Zsh.
# Pinned to an exact commit so upstream pushes don't break builds; the
# vendored crates come from that commit's own Cargo.lock via cargoHash.
{
  rustPlatform,
  fetchFromGitHub,
}:
rustPlatform.buildRustPackage {
  pname = "zsuggestion";
  version = "unstable-2026-11-27";
  src = fetchFromGitHub {
    owner = "ko-k1";
    repo = "zsuggestion";
    rev = "3bf2f679cc17d00b45eedbfbe3e46ca814873504";
    sha256 = "sha256-56K407rWFhIEsfEEE4SG+eLOu9vR5TBpOz7C3L+92P8=";
  };
  cargoHash = "sha256-iyQ5YvtL/GmjC7+raPdjd+6BK5CN97Rx7VCAnoU/6WI=";
  doCheck = false;
}
