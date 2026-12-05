{ config, lib, options, pkgs, ... }:
let
  fzfFiles = {
    command = "fd --type f --hidden --exclude .git";
    options = [ "--preview 'bat --color=always --paging=never -- {}'" ];
  };
  fzfDirectories = {
    command = "fd --type d --hidden --exclude .git";
    options = [ "--preview 'eza --all -- {}'" ];
  };
in
{
  home.sessionVariables = { EDITOR = "nvim"; VISUAL = "nvim"; };
  home.sessionPath = [ "$HOME/.local/bin" ];
  # Merge with the Zsh module's ./ keys, but match canonical paths in the
  # Home Manager collision checker.
  home.file = lib.genAttrs [ "./.zshrc" "./.zshenv" ] (name: {
    target = lib.mkForce (lib.removePrefix "./" name);
    force = true;
  });

  programs = {
    zsh = {
      enable = true;
      dotDir = config.home.homeDirectory;
      defaultKeymap = "viins";
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;
      history = {
        path = "$HOME/.zsh_history";
        size = 50000;
        save = 50000;
        share = true;
        ignoreSpace = true;
        ignoreAllDups = true;
        saveNoDups = true;
      };
      setOptions = [ "HIST_EXPIRE_DUPS_FIRST" ];
      shellAliases = {
        ls = "eza";
        la = "eza --all";
        lt = "eza --tree";
        cat = "bat --paging=never";
      };
      initContent = lib.mkOrder 950 ''
        zstyle ':completion:*' menu no
        zstyle ':fzf-tab:*' use-fzf-default-opts yes
        source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
        source ${pkgs.fzf-git-sh}/share/fzf-git-sh/fzf-git.sh

        cd() {
          if (( $# != 1 )) || [[ $1 == -* || -d $1 ]]; then
            builtin cd "$@"
          else
            z "$@"
          fi
        }
      '';
    };
    bat.enable = true;
    eza = {
      enable = true;
      enableZshIntegration = false;
    };
    direnv = {
      enable = true;
      enableZshIntegration = true;
    };
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
    fzf = {
      enable = true;
      enableZshIntegration = true;
    } // (if options.programs.fzf ? fileWidget then {
      fileWidget = fzfFiles;
      changeDirWidget = fzfDirectories;
    } else {
      fileWidgetCommand = fzfFiles.command;
      fileWidgetOptions = fzfFiles.options;
      changeDirWidgetCommand = fzfDirectories.command;
      changeDirWidgetOptions = fzfDirectories.options;
    });
    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        format = "$hostname\${custom.repo}$directory$git_branch$git_status$status$line_break$character";
        right_format = "";
        hostname = { ssh_only = true; format = "[$hostname]($style) "; };
        directory = {
          truncate_to_repo = true;
          truncation_length = 1;
          truncation_symbol = "…/";
        };
        # Starship's directory module drops the repo root when it truncates
        # deeply nested paths. Show it separately only below the root.
        custom.repo = {
          require_repo = true;
          when = true;
          shell = [ "${pkgs.runtimeShell}" ];
          command = ''
            info=$(git rev-parse --show-prefix --show-toplevel 2>/dev/null) || exit 1
            case "$info" in
              '
            '*) exit 0 ;;
            esac
            printf '%s' "''${info##*/}"
          '';
          format = "([$output/]($style))";
          style = "bold";
        };
        git_branch.format = "[$branch]($style) ";
        git_status = {
          format = "([$all_status]($style) )";
          conflicted = "!";
          modified = "*";
          staged = "+";
          untracked = "?";
          deleted = "-";
          renamed = ">";
          stashed = "";
          ahead = "";
          behind = "";
          diverged = "";
          up_to_date = "";
        };
        status = { disabled = false; format = "[exit $status]($style) "; };
        character = {
          success_symbol = "[❯](bold)";
          error_symbol = "[❯](bold)";
          vimcmd_symbol = "[❮](bold)";
        };
      };
    };
  };
}
