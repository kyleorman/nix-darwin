{ pkgs, lib, ... }:

let
  sshKeyPath = builtins.toPath "/Users/ko/.ssh/id_ed25519.pub";
  sshKeyExists = builtins.pathExists sshKeyPath;
in
{
  programs.git = {
    enable = true;

    # --- SSH commit signing (only if key exists) ---
    signing = lib.mkIf sshKeyExists {
      key = "~/.ssh/id_ed25519.pub";
      signByDefault = true;
      format = "ssh";
    };

    # --- Core settings ---
    settings = {
      user.name = "Kyle Orman";
      user.email = "kaorman@uark.edu";

      init.defaultBranch = "main";
      push.autoSetupRemote = true;
      pull.rebase = true;

      # Merge conflict style with ancestor context
      merge.conflictstyle = "zdiff3";

      # Better diff algorithm
      diff.algorithm = "histogram";

      # Auto-fix whitespace in apply/rebase
      apply.whitespace = "fix";

      # Reuse recorded resolution of merge conflicts
      rerere.enabled = true;

      # Sort branches by most recent commit
      branch.sort = "-committerdate";

      # Colorful output
      color.ui = "auto";

      # Detect renames and copies in diff
      diff.renames = "copies";

      # Auto-stash before rebase, pop after
      rebase.autoStash = true;

      # Show diff in commit message editor
      commit.verbose = true;

      # --- Aliases ---
      alias = {
        st = "status -sb";
        co = "checkout";
        cb = "checkout -b";
        cm = "commit -m";
        ca = "commit --amend";
        can = "commit --amend --no-edit";
        unstage = "reset HEAD --";
        last = "log -1 HEAD --stat";
        lg = "log --graph --pretty=format:'%C(auto)%h%d %s %C(dim)%an, %ar%C(reset)' --abbrev-commit";
        lla = "log --graph --pretty=format:'%C(auto)%h%d %s %C(dim)%an, %ar%C(reset)' --abbrev-commit --all";
        branches = "branch -a --sort=-committerdate --format='%(color:bold)%(refname:short)%(color:reset) %(color:dim)%(committerdate:relative)%(color:reset)'";
        stash-all = "stash save --include-untracked";
        wip = "!git add -A && git commit -m 'wip: work in progress'";
        undo = "reset --soft HEAD~1";
        # Show what you'd be pushing
        outgoing = "log @{u}..";
        incoming = "log ..@{u}";
      };
    } // lib.optionalAttrs sshKeyExists {
      gpg.ssh.allowedSignersFile = "~/.config/git/allowed_signers";
    };

    # --- Ignore patterns (global) ---
    ignores = [
      ".DS_Store"
      "*.swp"
      "*.swo"
      "*~"
      ".direnv/"
      ".envrc"
      "result"
    ];
  };

  # --- Delta (better diff viewer) ---
  programs.delta = {
    enable = true;
    options = {
      navigate = true;
      side-by-side = true;
      line-numbers = true;
      syntax-theme = "Catppuccin Mocha";
      dark = true;
    };
  };

  # --- Create allowed_signers file for SSH signature verification ---
  home.file.".config/git/allowed_signers" = lib.mkIf sshKeyExists {
    text = "kaorman@uark.edu namespaces=\"git\" ${builtins.readFile sshKeyPath}";
  };
}
