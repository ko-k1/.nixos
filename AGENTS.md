# koki's NixOS + Nix-on-Droid configuration (v2)

Flake-managed NixOS + Home Manager + Nix-on-Droid (Android) + devshells +
direnv setup. NixOS is applied with one command: `./setup.sh` (see
`setup.sh --help`).

## Layout

- `flake.nix`          entrypoint: inputs (nixpkgs = nixos-unstable, nixpkgs-unstable follows it, home-manager master, nix-on-droid (launcher fork), sonora, claude-desktop, helium-browser, catppuccin/nix, lazyvim-nix), nixosConfigurations, nixOnDroidConfigurations, homeConfigurations, devShells, overlays, formatter (`nixfmt`)
- `setup.sh`           one-shot bootstrap: preflight → hardware-configuration → one `nixos-rebuild` run
- `hosts/<name>/`      machine entries: NixOS hosts use `default.nix` (imports modules) + `hardware-configuration.nix`; the Nix-on-Droid host has no hardware file.
  - `hosts/common.nix` shared helper for stub hardware configurations (used by desktop, laptop, vm)
  - `hosts/mobile/` groups Nix-on-Droid (aarch64 Android) device profiles; each device gets a subdirectory.
  - `hosts/mobile/redmagic10pro/` current Nix-on-Droid device profile: `default.nix` + `environment.nix` (base CLI + AI CLIs opencode/claude-code/codex from `unstable`), `development.nix` (Git/Rust/Python/build tools), `security.nix` (DNS/HTTP/TLS/recon; no raw-socket tools), `services.nix` (openssh + `sshd-start`/`sshd-stop`/`sshd-status` with port probe and log); no `hardware-configuration.nix`
- `modules/`           system modules, grouped by concern:
  - `system/` nix (settings+GC), boot, locale, networking, packages, security, users
  - `desktop/` audio, file-manager (Thunar fallback + GVfs/UDisks2/Tumbler; Dolphin default is a home package), fonts, portal (shared xdg base + `NIXOS_OZONE_WL`), ly, hyprland, niri
  - `development/` git, languages (nix-ld), tool (direnv)
  - `hardware/` amd (AMD GPUs only — not imported on h4ck1ng-h0st), nvidia (RTX 2080 Ti, `open=false`, `production` driver)
  - `services/` docker, podman, printing, ollama, sunshine, ssh
  - `programs/` gaming (firefox, steam, wireshark), helium (browser; explicit Wayland flags, its binary wrapper ignores `NIXOS_OZONE_WL`), claude-desktop (Cowork: OVMF/virtiofsd links, vhost_vsock, kvm group)
- `home/<user>/`       Home Manager modules: `default.nix` + per-concern files
  - `packages.nix` full user package list (`unstable` via extraSpecialArgs)
  - `mobile.nix` Nix-on-Droid Home Manager entrypoint: imports only terminal-safe modules (`git`, `shell`, `tmux`, `zsuggestion`, `programs/gnupg`, `programs/starship`) and sets `systemd.user.enable = false`; the LazyVim/Neovim module is desktop-only, and a plain Neovim comes from `hosts/mobile/redmagic10pro/environment.nix`; do not add GUI/desktop modules
  - `theme.nix` unified Catppuccin Mocha/Blue: GTK3/4, Qt5/6 via Kvantum (catppuccin/nix, `autoEnable = false`), Papirus folders, Bibata cursor, dconf dark pref; rofi/btop themes templated from `catppuccin.sources` (`@ctp-rofi@`, `@ctp-btop@`); `shell.nix` bash/zsh/fish/fzf (shared aliases in `home.shellAliases`); `zsuggestion.nix` user config (package in `pkgs/zsuggestion.nix`)
  - `hyprland.nix` / `niri.nix` / `waybar.nix` user-side compositor config (enablement is system-side via `myDesktop.*.enable`)
  - `programs/` per-program modules (kitty, foot, alacritty, wezterm, starship, yazi, nvim); starship loads `dotfiles/starship/starship.toml` (Catppuccin Mocha)
  - `programs/nvim/` LazyVim via lazyvim-nix (`programs.lazyvim`; Mason disabled, LSP servers/formatters in `extraPackages`)
  - `apps.nix` wires misc app configs from `dotfiles/` (cava, ghostty, fastfetch, rofi, btop, nwg-dock, opencode, kilo, gh, zed, vscode, fcitx5, easyeffects, mimeapps)
  - `mutable.nix` `koki.mutableFiles` option: writable copies for configs apps rewrite (re-copied only when the repo source changes; overwritten local edits kept as `*.hm-prev`)
  - `dotfiles/` hand-written app configs (incl. `hypr/`, `niri/`, `waybar/`, `starship/`) managed verbatim via `xdg.configFile` or `koki.mutableFiles`; edit here, not in `~/.config`. Store paths are templated (`@btop@`, `@rofi@`), never hard-coded
- `lib/`               flake helpers: `mkSystem`, `mkHome`, `mkNixOnDroid`, `mkPkgsWithOverlays`/`mkPkgs` (single `nixpkgsConfig` incl. `allowUnfree` + insecure allowlist; wires overlays, claude-desktop/helium-browser modules, `unstable`, `backupFileExtension`; `mkNixOnDroid` applies `nix-on-droid.overlays.default` and the terminal-only `mobile.nix` entrypoint)
- `overlays/`          one file per concern (`ly`, `waybar`, `bibata`) composed in `default.nix` + local packages
- `pkgs/`              custom packages (callPackage-able)
  - `pkgs/my-package/` custom package definition (`default.nix`)
  - `pkgs/scripts.nix`  custom rebuild helpers (as `pkgs.myScripts.*`): NixOS `nix-rebuild`/`nix-check` and Nix-on-Droid `nix-rebuild-mobile`/`nix-check-mobile`; `nix-rebuild` owns the repo path (`nxrb` alias calls it)
  - `pkgs/hyprglass.nix`, `pkgs/zsuggestion.nix` pinned third-party builds
- `patches/`           upstream fix patches: ly bigclock color + waybar lua dispatch (via overlays), optional nvidia kernel patch (applied in `modules/hardware/nvidia.nix` to the `production` driver; empty = no-op)
- `devshells/`         per-language dev shells
  - `devshells/common.nix` shared devshell template (base tools + `packages` param)
  - `devshells/all.nix` integrated shell merging every language shell via `inputsFrom` (`nix develop .#all`)

## Commands

- bootstrap:    `./setup.sh` (or `./setup.sh --mode dry|test|boot`)
- rebuild:      `sudo nixos-rebuild switch --flake .#h4ck1ng-h0st`
- dry build:    `sudo nixos-rebuild build --flake .#h4ck1ng-h0st`
- home:         `home-manager switch --flake .#koki`
- android:      `nix-on-droid switch --flake ~/.nixos#mobile`
- android eval: `nix eval --impure --raw .#nixOnDroidConfigurations.mobile.config.build.activationPackage.drvPath`
- check:        `nix flake check`
- shells:       `nix develop` / `nix develop .#all` (everything) (or `. /devshells/...` via direnv)
- format:       `nix fmt`

## Conventions

- Host entry files are always `default.nix`.
- System modules own enablement (`myDesktop.*.enable`, services); home modules own user config. Never write `home-manager.users.*` from `modules/`.
- Nix-on-Droid is a separate flake output (`nixOnDroidConfigurations`), not a NixOS host. Never import it into `mkSystem` or add NixOS-only options (`systemd`, `boot`, `networking.firewall`, ...) to `hosts/mobile/`. Mobile Home Manager keeps `systemd.user.enable = false`; there is no systemd session on Android.
- `hosts/mobile/<device>/` is the Android entrypoint; do not add `hardware-configuration.nix` there. Keep the base/development/security/services split.
- Mobile Home Manager config lives in `home/koki/mobile.nix`; import only terminal-safe modules. Do not import `packages.nix`, `theme.nix`, compositors, Waybar, or terminal-emulator modules.
- SSH on Android is user-managed (`sshd-start`/`sshd-stop`/`sshd-status`); there is no systemd service. Connect as `nix-on-droid`; password auth is disabled and keys go in `~/.ssh/authorized_keys`. Logs are in `~/.ssh/sshd.log`.
- Full Nix-on-Droid activation evaluation needs `--impure` (the fork hardcodes proot store paths); `nix-on-droid switch` adds it internally.
- nvim lives only in `home/koki/programs/nvim/`.
- Fonts live only in `modules/desktop/fonts.nix` (not in `home/koki/packages.nix`).
- nixpkgs config (`allowUnfree`, `permittedInsecurePackages`) lives only in `lib/helpers.nix` `nixpkgsConfig`.
- `h4ck1ng-h0st` (NixOS) and `mobile` (Nix-on-Droid) are the wired configurations; other hosts are stubs.
- Add a new module: create the file under `modules/`, import it from `hosts/<host>/default.nix`.
- Add a new home module: create the file under `home/koki/`, import it from `home/koki/default.nix`.
- Empty module files should include a `# Placeholder — pending implementation` comment.
- Stub hosts (desktop, laptop, vm) share `hosts/common.nix` for their hardware configuration.
- Devshells share `devshells/common.nix` as a template.
- SSH (NixOS): password logins are still ON (no authorized keys yet). Add keys in `modules/services/ssh.nix` first, then set `PasswordAuthentication`/`KbdInteractiveAuthentication = false`.
- Third-party module inputs (`claude-desktop`, `helium-browser`, `nix-on-droid`) run code at activation: update them separately (`nix flake update ...`) and review the upstream diff before rebuilding. `nix-on-droid` is pinned to the launcher fork; its proot store paths are version-sensitive.
