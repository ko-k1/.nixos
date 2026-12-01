# koki's NixOS + Nix-on-Droid configuration

Flake-managed NixOS + Home Manager + Nix-on-Droid (Android) + devshells +
direnv. The NixOS host is applied with one command:

```sh
./setup.sh                 # switch to .#h4ck1ng-h0st (prompts once to confirm)
./setup.sh -y              # same, no prompt
./setup.sh --mode dry      # build only, no sudo, no changes
./setup.sh --mode boot     # activate on next reboot
./setup.sh --mode test     # activate until next reboot
```

Day-to-day (after bootstrap): `sudo nixos-rebuild switch --flake .#h4ck1ng-h0st`
(or the `nix-rebuild` helper). Other helpers: `nix flake check`, `nix fmt`,
`nix develop` (per-language shells in `devshells/`).

## After a fresh NixOS install

1. `passwd koki` — set the user password (no default is shipped).
2. Add SSH public key(s) in `modules/services/ssh.nix`, then rebuild
   (password logins are disabled by default).
3. `nix flake lock` once with network access if inputs were edited.

## Hosts

- `h4ck1ng-h0st` — AMD CPU + NVIDIA RTX 2080 Ti, ly → Hyprland / Niri.
  `desktop`, `laptop`, `vm` are stubs.
- `mobile` — aarch64 Android device running Nix-on-Droid.
  This is a separate `nixOnDroidConfigurations` output, not a NixOS host:
  no `hardware-configuration.nix`, systemd, or root. The Home Manager
  entrypoint is `home/koki/mobile.nix` (terminal-only modules).
- Compositors toggle via `myDesktop.{hyprland,niri}.enable`
  (all default on; pick your session in ly).

## Nix-on-Droid (mobile)

Deploy from the device (the repo is checked out at `~/.nixos`):

```sh
cd ~/.nixos
nix-on-droid switch --flake .#mobile
```

The shared `nxrb` / `rebuild` aliases call `nix-rebuild`; on mobile it wraps
`nix-on-droid switch`. `check` runs `nix flake check --impure --no-build`
and then always evaluates the Android activation, including when extra flags
are passed. Both helpers live in `pkgs/scripts.nix`.

Layout:

- `hosts/mobile/redmagic10pro/` — Nix-on-Droid device profile: `default.nix`
  (state, timezone, login shell, Android integration, terminal colours),
  `environment.nix` (base CLI, plain Neovim, AI CLIs: opencode,
  claude-code, codex), `development.nix` (Git, Rust, Python, build tools),
  `security.nix` (DNS/HTTP/TLS/recon), `services.nix` (user-managed sshd
  with a port probe and log).
- `home/koki/mobile.nix` — terminal-only Home Manager entrypoint: git,
  shell/zsh (aliases, fzf, zsuggestion), tmux, starship, gpg, and the shared
  opencode config. Neovim is a plain package from the host environment; the
  LazyVim config is not imported on mobile. `systemd.user.enable = false`
  keeps Home Manager from writing systemd units or pulling systemd into the
  activation closure.
- `lib/helpers.nix` — `mkNixOnDroid` builds the output with the pinned
  `PickleHik3/nix-on-droid/launcher-nix` fork; its `nixpkgs` and
  `home-manager` inputs follow this flake.

The fork uses hardcoded proot store paths, so a full activation
evaluation needs `--impure` (the `nix-on-droid` CLI adds it itself):

```sh
nix eval --impure --raw \
  .#nixOnDroidConfigurations.mobile.config.build.activationPackage.drvPath
```

`nix flake check` does not know the `nixOnDroidConfigurations` output and
prints an "unknown flake output" warning; the `check` helper (or the eval
command above) forces the Android evaluation.

### Android limitations

- Unrooted PRoot environment: no systemd and no boot autostart. Android
  may stop background processes; hold `termux-wake-lock` (or keep a
  foreground terminal) for long builds and SSH sessions.
- SSH is user-managed: `sshd-start`, `sshd-stop`, `sshd-status` (port
  8023 by default, override with `SSHD_PORT`). Connect as
  `nix-on-droid@<device>` and add your public key to
  `~/.ssh/authorized_keys`; password and keyboard-interactive auth are
  disabled. There is no service manager, so start it manually (tmux is a
  good place). `sshd-status` probes the port rather than trusting a stale
  pidfile and exits non-zero when sshd is not running; logs are in
  `~/.ssh/sshd.log` and the last port is recorded in `~/.ssh/sshd.port`.
  SFTP and `scp` work (the server enables the internal SFTP subsystem).
- Home Manager's systemd module is explicitly disabled, so nothing on the
  Android side writes systemd units or tries to talk to a systemd session.
- Tools needing root or raw sockets are not supported: tcpdump, masscan,
  nmap SYN/UDP scans, ICMP traceroute/mtr. `nmap -sT` (TCP connect) works.
- Not every nixpkgs package builds or runs on aarch64; the environment
  sticks to packages available for `aarch64-linux`. Debian/Kali PRoot
  environments are external and independent; this flake does not install
  extra package managers.
- Desktop/GUI Home Manager modules (compositors, Waybar, terminal
  emulators, themes) are not imported on Android.

The first switch downloads/builds the aarch64 environment (roughly 1 GB
download / 3 GB unpacked with the current lock) and compiles a few
packages on-device, so run it on power with a wake lock.
`termux-reload-settings` applies the terminal colours after the switch.
