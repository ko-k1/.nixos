# Yazi, the terminal file manager. GUI file management stays in Dolphin
# (home/koki/packages.nix; themed in theme.nix); this is the terminal side,
# with the Catppuccin theme enabled in theme.nix. The `y` shell wrapper
# (provided by the module) changes the shell's cwd to the last visited
# directory on exit.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  programs.yazi = {
    enable = true;
    enableBashIntegration = true;
    enableFishIntegration = true;
    enableZshIntegration = true;

    # The nixpkgs wrapper already ships jq/poppler/7zz/ffmpeg/fd/ripgrep/fzf/
    # zoxide/imagemagick/chafa/resvg for previews and integrations. Only add
    # what it is missing.
    extraPackages = with pkgs; [
      unrar
    ];

    settings = {
      mgr = {
        sort_by = "natural";
        sort_dir_first = true;
        linemode = "size";
        show_hidden = false;
        show_symlink = true;
        scrolloff = 5;
      };
      preview = {
        wrap = "yes";
        tab_size = 2;
      };
      # `o`/`Enter` keep the default xdg-open opener. `O` lists this reveal
      # entry, and `R` binds it directly: reveal the hovered file in Dolphin
      # (orphaned so it survives Yazi exiting).
      opener.reveal = [
        {
          run = "dolphin --select %s1";
          orphan = true;
          desc = "Reveal in Dolphin";
        }
      ];
    };

    keymap.mgr.prepend_keymap = [
      {
        on = "R";
        run = "shell 'dolphin --select %s1' --orphan";
        desc = "Reveal in Dolphin";
      }
    ];
  };
}
