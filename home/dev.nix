{ pkgs, ... }:

{
  programs = {
    # --- Direnv (automatic project environments) ---
    direnv = {
      enable = true;
      nix-direnv.enable = true;
      # Silence the verbose direnv output
      config.global.hide_env_diff = true;
    };
  };

  # --- Direnv template for quick project setup ---
  # Usage: echo "use flake" > .envrc && direnv allow
  home.file.".config/direnv/direnvrc".text = ''
    # Layout function for Python venvs
    layout_python() {
      local python=''${1:-python3}
      [[ $# -gt 0 ]] && shift
      unset PYTHONHOME
      if [[ -n $VIRTUAL_ENV ]]; then
        VIRTUAL_ENV=$(realpath "$VIRTUAL_ENV")
      else
        local python_version
        python_version=$("$python" -c "import platform; print(platform.python_version())")
        if [[ -z $python_version ]]; then
          log_error "Could not detect Python version"
          return 1
        fi
        VIRTUAL_ENV=$PWD/.direnv/python-venv-$python_version
      fi
      export VIRTUAL_ENV
      if [[ ! -d $VIRTUAL_ENV ]]; then
        log_status "no venv found; creating $VIRTUAL_ENV"
        "$python" -m venv "$VIRTUAL_ENV"
      fi
      PATH_add "$VIRTUAL_ENV/bin"
    }
  '';

  # --- Example flake templates for dev shells ---
  # Place these in a templates directory so you can: nix flake init -t ~/.config/nix-darwin#python
  home.file.".config/nix-templates/python/flake.nix".text = ''
    {
      description = "Python dev environment";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      inputs.flake-utils.url = "github:numtide/flake-utils";

      outputs = { nixpkgs, flake-utils, ... }:
        flake-utils.lib.eachDefaultSystem (system:
          let pkgs = nixpkgs.legacyPackages.''${system}; in
          {
            devShells.default = pkgs.mkShell {
              packages = with pkgs; [
                python3
                python3Packages.pip
                python3Packages.virtualenv
                ruff
                pyright
              ];
              shellHook = '''
                echo "Python $(python3 --version | cut -d' ' -f2) dev shell"
              ''';
            };
          });
    }
  '';

  home.file.".config/nix-templates/rust/flake.nix".text = ''
    {
      description = "Rust dev environment";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      inputs.flake-utils.url = "github:numtide/flake-utils";

      outputs = { nixpkgs, flake-utils, ... }:
        flake-utils.lib.eachDefaultSystem (system:
          let pkgs = nixpkgs.legacyPackages.''${system}; in
          {
            devShells.default = pkgs.mkShell {
              packages = with pkgs; [
                rustc
                cargo
                rustfmt
                clippy
                rust-analyzer
                pkg-config
                openssl
              ];
              RUST_SRC_PATH = "''${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
              shellHook = '''
                echo "Rust $(rustc --version | cut -d' ' -f2) dev shell"
              ''';
            };
          });
    }
  '';

  home.file.".config/nix-templates/cpp/flake.nix".text = ''
    {
      description = "C/C++ dev environment";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      inputs.flake-utils.url = "github:numtide/flake-utils";

      outputs = { nixpkgs, flake-utils, ... }:
        flake-utils.lib.eachDefaultSystem (system:
          let pkgs = nixpkgs.legacyPackages.''${system}; in
          {
            devShells.default = pkgs.mkShell {
              packages = with pkgs; [
                gcc
                clang
                cmake
                gnumake
                gdb
                valgrind
                clang-tools
                pkg-config
                bear
              ];
              shellHook = '''
                echo "C/C++ dev shell (GCC $(gcc --version | head -1 | grep -oP '\d+\.\d+\.\d+'))"
              ''';
            };
          });
    }
  '';

  home.file.".config/nix-templates/hdl/flake.nix".text = ''
    {
      description = "SystemVerilog / VHDL simulation and verification environment";
      inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
      inputs.flake-utils.url = "github:numtide/flake-utils";

      outputs = { nixpkgs, flake-utils, ... }:
        flake-utils.lib.eachDefaultSystem (system:
          let
            pkgs = nixpkgs.legacyPackages.''${system};
            pythonPkgs = pkgs.python3Packages;
          in
          {
            devShells = {
              # Default shell: simulation + linting
              default = pkgs.mkShell {
                packages = with pkgs; [
                  # --- Simulators ---
                  verilator       # SystemVerilog simulator/compiler
                  iverilog        # Icarus Verilog
                  nvc             # VHDL simulator (macOS-compatible alternative to GHDL)

                  # --- Linting / Formatting ---
                  verible         # SV linter + formatter + LSP
                  svlint          # SV linter
                  svls            # SV language server
                  vhdl-ls         # VHDL language server

                  # --- Waveform viewing ---
                  gtkwave         # Classic waveform viewer
                  surfer          # Modern waveform viewer

                  # --- Build / Package management ---
                  fusesoc         # HDL package manager and build tool

                  # --- Utilities ---
                  python3
                  gnumake
                ];
                shellHook = '''
                  echo "HDL dev shell"
                  echo "  Simulators: verilator $(verilator --version 2>&1 | head -1 | awk '{print $2}'), iverilog, nvc"
                  echo "  Linters:    verible, svlint"
                  echo "  Viewers:    gtkwave, surfer"
                  echo "  Run 'nix develop .#cocotb' for Python testbench support"
                ''';
              };

              # Cocotb shell: adds Python-based verification
              cocotb = pkgs.mkShell {
                packages = with pkgs; [
                  # Simulators (cocotb needs one as backend)
                  verilator
                  iverilog
                  nvc

                  # Linting
                  verible
                  svlint
                  svls
                  vhdl-ls

                  # Waveform
                  gtkwave
                  surfer

                  # Python + cocotb
                  (python3.withPackages (ps: with ps; [
                    cocotb
                    cocotb-bus
                    pytest
                    numpy
                  ]))

                  fusesoc
                  gnumake
                ];
                shellHook = '''
                  echo "HDL + cocotb dev shell"
                  echo "  Cocotb $(python3 -c 'import cocotb; print(cocotb.__version__)' 2>/dev/null || echo 'available')"
                  echo "  Use: make sim SIM=verilator  (or SIM=icarus, SIM=nvc)"
                ''';
              };
            };
          });
    }
  '';

  # --- .envrc templates ---
  home.file.".config/nix-templates/envrc-nix".text = ''
    use flake
  '';

  home.file.".config/nix-templates/hdl/.envrc".text = ''
    use flake
  '';

  home.file.".config/nix-templates/hdl/.gitignore".text = ''
    # Build artifacts
    obj_dir/
    *.o
    *.a
    *.vcd
    *.fst
    *.ghw
    *.cf

    # Simulation
    sim_build/
    results.xml
    __pycache__/

    # Direnv
    .direnv/

    # FuseSoC
    build/

    # Editor
    *.swp
    *~
  '';

  # --- Neovim LSP configuration reference ---
  # Drop this in your neovim config to wire up HDL language servers.
  # The LSPs are installed globally via nix, so Mason is not needed for these.
  home.file.".config/nix-templates/hdl/nvim-lsp-example.lua".text = ''
    -- Example Neovim LSP config for SystemVerilog / VHDL
    -- Add to your existing LSP setup (e.g. in after/plugin/lsp.lua)
    --
    -- These servers are installed globally via nix-darwin,
    -- so no Mason setup is needed for them.

    -- Option 1: verible (recommended for SystemVerilog)
    -- Provides: linting, formatting, indexing, language server
    -- require('lspconfig').verible.setup({
    --   cmd = { 'verible-verilog-ls' },
    --   filetypes = { 'systemverilog', 'verilog' },
    --   root_dir = require('lspconfig.util').root_pattern('.git', 'flake.nix'),
    -- })

    -- Option 2: svls (lighter alternative SV language server)
    -- require('lspconfig').svls.setup({
    --   cmd = { 'svls' },
    --   filetypes = { 'systemverilog', 'verilog' },
    -- })

    -- VHDL language server
    -- require('lspconfig').vhdl_ls.setup({
    --   cmd = { 'vhdl_ls' },
    --   filetypes = { 'vhdl' },
    -- })
  '';
}
