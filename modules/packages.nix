{ pkgs, ... }:

{
  environment.systemPackages = with pkgs; [
    # --- Editors ---
    neovim

    # --- Neovim runtime deps (Mason, Treesitter, etc.) ---
    gcc
    gnumake
    nodejs_22
    python3
    unzip
    cargo

    # --- Core CLI ---
    git
    curl
    wget
    tmux

    # --- Search / navigation ---
    ripgrep
    fd
    fzf
    zoxide
    tree

    # --- Modern CLI replacements ---
    eza
    bat
    delta
    jq
    htop
    tldr

    # --- Dev tools ---
    direnv
    ccache
    starship

    # --- HDL / RTL (always available for editor LSP integration) ---
    svls          # SystemVerilog language server
    svlint        # SystemVerilog linter
    vhdl-ls       # VHDL language server
    surfer        # modern waveform viewer (alternative to gtkwave)
    # NOTE: verible fails to build from source on macOS (Bazel/Xcode issue).
    # Install via: brew install verible   (or use it inside a dev shell)

    # --- Build tools ---
    autoconf
    automake
    libtool
    pkg-config
    boost
  ];
}
