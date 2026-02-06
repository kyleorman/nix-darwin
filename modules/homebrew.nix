{ ... }:

{
  homebrew = {
    enable = true;

    onActivation = {
      autoUpdate = true;
      cleanup = "zap";
      upgrade = true;
    };

    taps = [
      "nikitabobko/tap"
      "FelixKratz/formulae"
      "chipsalliance/verible"
    ];

    casks = [
      "ghostty"
      "surge-xt"
      "nikitabobko/tap/aerospace"
    ];

    brews = [
      # --- Window management ---
      "FelixKratz/formulae/borders"

      # --- Audio production stack ---
      "aubio"
      "carla"
      "fftw"
      "jack"
      "lilv"
      "rubberband"
      "taglib"
      "vamp-plugin-sdk"

      # --- GTK bindings (Ardour/Carla GUI deps) ---
      "gtkmm"
      "gtkmm3"

      # --- Hardware / system libs ---
      "hidapi"
      "libarchive"
      "libltc"
      "libusb"

      # --- HDL tools (not buildable from nixpkgs on macOS) ---
      "chipsalliance/verible/verible"  # SV linter, formatter, and language server

      # --- Dev tools not in nixpkgs ---
      "opencode"

      # --- Pinned Python ---
      "python@3.11"
    ];
  };
}
