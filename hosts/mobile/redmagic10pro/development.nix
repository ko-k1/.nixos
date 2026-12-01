# Development toolchain. Native aarch64 builds work inside the proot, but
# heavy compiles are slow and should run in the foreground with a wake lock.
{ pkgs, ... }:
{
  environment.packages = with pkgs; [
    # Version control (the SSH client/server comes from services.nix;
    # tmux and rsync are in environment.nix)
    git
    gh

    # Native build toolchain
    gcc
    gnumake
    cmake
    pkg-config
    binutils
    autoconf
    automake
    libtool
    patch
    gettext
    file

    # Rust
    rustc
    cargo
    rustfmt
    clippy
    rust-analyzer

    # Python
    python3
    uv
    ruff
    pyright
  ];

  environment.sessionVariables = {
    # uv's downloaded standalone Pythons expect /lib/ld-linux-aarch64.so.1,
    # which does not exist inside the proot. Use the nix python3 instead.
    UV_PYTHON_DOWNLOADS = "never";
    UV_PYTHON_PREFERENCE = "only-system";
  };
}
