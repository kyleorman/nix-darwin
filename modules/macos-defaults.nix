{ ... }:

{
  system.defaults = {

    # --- Global preferences ---
    NSGlobalDomain = {
      AppleShowAllExtensions = true;
      AppleShowAllFiles = true;

      # Fast key repeat
      InitialKeyRepeat = 15;
      KeyRepeat = 2;

      # Disable auto-corrections
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;

      # Natural scrolling
      "com.apple.swipescrolldirection" = true;

      # Expand save/print panels by default
      NSNavPanelExpandedStateForSaveMode = true;
      NSNavPanelExpandedStateForSaveMode2 = true;
      PMPrintingExpandedStateForPrint = true;
      PMPrintingExpandedStateForPrint2 = true;

      # Use scroll gesture with Ctrl to zoom
      AppleEnableMouseSwipeNavigateWithScrolls = true;
    };

    # --- Dock ---
    dock = {
      autohide = true;
      autohide-delay = 0.0;          # remove dock reveal delay
      autohide-time-modifier = 0.4;  # faster dock animation
      mru-spaces = false;            # don't rearrange Spaces
      show-recents = false;
      tilesize = 48;
      launchanim = false;            # disable launch bounce animation
      expose-group-apps = true;      # group windows by app in Mission Control
    };

    # --- Finder ---
    finder = {
      AppleShowAllExtensions = true;
      QuitMenuItem = true;
      ShowPathbar = true;
      ShowStatusBar = true;
      FXPreferredViewStyle = "Nlsv"; # list view by default
      FXEnableExtensionChangeWarning = false;
      _FXShowPosixPathInTitle = true; # show full path in title bar
    };

    # --- Trackpad ---
    trackpad = {
      Clicking = true;
      TrackpadRightClick = true;
      TrackpadThreeFingerDrag = true;
    };

    # --- Screenshots ---
    screencapture = {
      location = "~/Screenshots";
      type = "png";
      disable-shadow = true;
    };

    # --- Login window ---
    loginwindow = {
      GuestEnabled = false;
    };

    # --- Spaces / Mission Control ---
    spaces = {
      spans-displays = false;  # each display has independent Spaces
    };
  };

  # Create the Screenshots directory
  system.activationScripts.preActivation.text = ''
    mkdir -p "$HOME/Screenshots"
  '';
}
