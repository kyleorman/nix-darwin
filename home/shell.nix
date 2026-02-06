{ pkgs, ... }:

{
  # --- AeroSpace tiling window manager config ---
  home.file.".config/aerospace/aerospace.toml" = {
    source = ../aerospace.toml;
  };

  # --- Clone fzf-git.sh ---
  home.file."fzf-git.sh" = {
    source = pkgs.fetchFromGitHub {
      owner = "junegunn";
      repo = "fzf-git.sh";
      rev = "main";
      sha256 = "sha256-9xa7th5qC1ZtZ8VYTEgYNqoCk6dIII4OvsCcrG8vuyc=";
    };
    recursive = true;
  };

  programs = {
    # --- Zsh ---
    zsh = {
      enable = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      shellAliases = {
        # Eza aliases
        ls  = "eza --group-directories-first --color=always --icons";
        ll  = "eza -lh --group-directories-first --icons";
        la  = "eza -lha --group-directories-first --icons";
        lt  = "eza --tree --level=2 --icons";
        lta = "eza --tree -a --icons";
        lst = "eza --tree --level=1 --icons";

        # Zoxide
        cd = "z";

        # Modern replacements
        cat = "bat";
        diff = "delta";
        grep = "rg";
        find = "fd";

        # Navigation
        ".." = "cd ..";
        "..." = "cd ../..";
        "...." = "cd ../../..";

        # Git shortcuts
        g = "git";
        gs = "git status -sb";
        gd = "git diff";
        gds = "git diff --staged";
        ga = "git add";
        gc = "git commit";
        gp = "git push";
        gl = "git pull";
        gco = "git checkout";
        gb = "git branch";
        glg = "git lg";

        # Nix rebuild
        rebuild = "sudo darwin-rebuild switch --flake ~/.config/nix-darwin";
        rebuild-trace = "sudo darwin-rebuild switch --flake ~/.config/nix-darwin --show-trace";
        flake-update = "nix flake update --flake ~/.config/nix-darwin";
      };

      initContent = ''
        # --- FZF Catppuccin Mocha theme ---
        fg="#CDD6F4"
        bg="#1E1E2E"
        bg_highlight="#313244"
        purple="#CBA6F7"
        blue="#89B4FA"
        cyan="#94E2D5"

        export FZF_DEFAULT_OPTS="--color=fg:''${fg},bg:''${bg},hl:''${purple},fg+:''${fg},bg+:''${bg_highlight},hl+:''${purple},info:''${blue},prompt:''${cyan},pointer:''${cyan},marker:''${cyan},spinner:''${cyan},header:''${cyan}"

        # --- Use fd instead of find for fzf ---
        export FZF_DEFAULT_COMMAND="fd --hidden --strip-cwd-prefix --exclude .git"
        export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
        export FZF_ALT_C_COMMAND="fd --type=d --hidden --strip-cwd-prefix --exclude .git"

        _fzf_compgen_path() {
          fd --hidden --exclude .git . "$1"
        }

        _fzf_compgen_dir() {
          fd --type=d --hidden --exclude .git . "$1"
        }

        # --- fzf-git.sh ---
        source ~/fzf-git.sh/fzf-git.sh

        # --- FZF previews ---
        show_file_or_dir_preview="if [ -d {} ]; then
            eza --tree --color=always {} | head -200
        elif file --mime-type {} | grep -q 'image/'; then
            if [ -n \"\$TMUX\" ] && command -v kitty >/dev/null 2>&1; then
                convert {} -resize '800x800>' -resize '50%x50%>' - | kitty +kitten icat --transfer-mode=stream --align left --stdin yes --passthrough tmux 2>/dev/null
            elif command -v kitty >/dev/null 2>&1; then
                convert {} -resize '800x800>' -resize '50%x50%>' - | kitty +kitten icat --transfer-mode=memory --align left --stdin yes 2>/dev/null
            else
                file -b {}
            fi
        else
            bat -n --color=always --line-range :500 {}
        fi"

        export FZF_CTRL_T_OPTS="--preview '$show_file_or_dir_preview'"
        export FZF_ALT_C_OPTS="--preview 'eza --tree --color=always {} | head -200'"

        _fzf_comprun() {
          local command=$1
          shift
          case "$command" in
            cd)           fzf --preview 'eza --tree --color=always {} | head -200' "$@" ;;
            export|unset) fzf --preview 'eval echo \$"{}"'         "$@" ;;
            ssh)          fzf --preview 'dig {}'                   "$@" ;;
            *)            fzf --preview "$show_file_or_dir_preview" "$@" ;;
          esac
        }
      '';
    };

    # --- Starship prompt ---
    starship = {
      enable = true;
      enableZshIntegration = true;
      settings = {
        add_newline = false;
        command_timeout = 1000;

        format = "$directory$git_branch$git_status$fill$cmd_duration$time\n$character";

        palette = "catppuccin_mocha";
        palettes.catppuccin_mocha = {
          rosewater = "#f5e0dc";
          flamingo = "#f2cdcd";
          pink = "#f5c2e7";
          mauve = "#cba6f7";
          red = "#f38ba8";
          maroon = "#eba0ac";
          peach = "#fab387";
          yellow = "#f9e2af";
          green = "#a6e3a1";
          teal = "#94e2d5";
          sky = "#89dceb";
          sapphire = "#74c7ec";
          blue = "#89b4fa";
          lavender = "#b4befe";
          text = "#cdd6f4";
          subtext1 = "#bac2de";
          subtext0 = "#a6adc8";
          overlay2 = "#9399b2";
          overlay1 = "#7f849c";
          overlay0 = "#6c7086";
          surface2 = "#585b70";
          surface1 = "#45475a";
          surface0 = "#313244";
          base = "#1e1e2e";
          mantle = "#181825";
          crust = "#11111b";
        };

        directory = {
          truncation_length = 3;
          truncation_symbol = ".../";
          style = "bold blue";
        };

        git_branch = {
          format = "[$symbol$branch]($style) ";
          symbol = "git:";
          style = "mauve";
        };

        git_status = {
          format = "[$all_status$ahead_behind]($style) ";
          style = "peach";
        };

        cmd_duration = {
          format = "[$duration]($style) ";
          style = "yellow";
        };

        time = {
          disabled = false;
          format = "[$time]($style)";
          time_format = "%H:%M";
          style = "overlay1";
        };

        character = {
          success_symbol = "[>](green)";
          error_symbol = "[>](red)";
        };
      };
    };

    # --- Zoxide (smart cd) ---
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    # --- fzf ---
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    # --- Tmux ---
    tmux = {
      enable = true;
      terminal = "tmux-256color";
      mouse = true;
      keyMode = "vi";
      baseIndex = 1;
      escapeTime = 0;
      historyLimit = 50000;
      prefix = "C-a";

      extraConfig = ''
        # True color support
        set -ag terminal-overrides ",xterm-256color:RGB"

        # Renumber windows on close
        set -g renumber-windows on

        # Split panes with | and -
        bind | split-window -h -c "#{pane_current_path}"
        bind - split-window -v -c "#{pane_current_path}"

        # New windows keep current path
        bind c new-window -c "#{pane_current_path}"

        # Vim-style pane navigation
        bind h select-pane -L
        bind j select-pane -D
        bind k select-pane -U
        bind l select-pane -R

        # Resize panes with Ctrl+hjkl
        bind -r C-h resize-pane -L 5
        bind -r C-j resize-pane -D 5
        bind -r C-k resize-pane -U 5
        bind -r C-l resize-pane -R 5

        # Quick reload
        bind r source-file ~/.config/tmux/tmux.conf \; display "Reloaded!"

        # Status bar styling
        set -g status-position top
        set -g status-style "bg=#1e1e2e,fg=#cdd6f4"
        set -g status-left "#[fg=#89b4fa,bold] #S "
        set -g status-right "#[fg=#a6adc8]%H:%M  %d-%b"
        set -g window-status-current-format "#[fg=#cba6f7,bold] #I:#W"
        set -g window-status-format "#[fg=#6c7086] #I:#W"
      '';
    };

    # --- Bat (better cat) ---
    bat = {
      enable = true;
      config = {
        theme = "Catppuccin Mocha";
      };
    };
  };
}
