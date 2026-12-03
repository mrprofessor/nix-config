{ config, pkgs, ... }:

{
  # Homebrew configuration
  nix-homebrew = {
    enable = true;
    user = "prof";
    autoMigrate = true;
  };

  homebrew = {
    enable = true;

    # Custom taps
    taps = [
      "nikitabobko/tap"
      "atlassian/acli"
      "ariga/homebrew-tap"
      "d12frosted/emacs-plus"
      "nolight132/tap"
      "kevengoncalves/tap"
    ];

    # Homebrew 6 turned on HOMEBREW_REQUIRE_TAP_TRUST, so it refuses to load
    # formulae/casks from non-official taps until they are trusted. nix-darwin
    # only grew `trusted = true` on taps/brews/casks after the 25.11 branch, so
    # emit the Brewfile lines by hand until that lands here. `brew bundle`
    # applies every `trusted:` option before it resolves anything, so these are
    # fine at the bottom of the file. Repeating the taps above is harmless;
    # tapping is idempotent.
    extraConfig = ''
      tap "nikitabobko/tap", trusted: true
      tap "atlassian/acli", trusted: true
      tap "ariga/homebrew-tap", trusted: true
      tap "steipete/tap", trusted: true
      tap "d12frosted/emacs-plus", trusted: true
      tap "nolight132/tap", trusted: true
      tap "kevengoncalves/tap", trusted: true
    '';

    # CLI tools via brew
    brews = [
      # Languages / runtimes
      "go"
      "uv"                                  # Python package manager
      "nvm"                                 # Node Version Manager
      "hugo"                                # Static blogging tool

      # Shell / CLI utilities
      "jq"                                  # JSON viewer
      "ripgrep"                             # Faster grep
      "terminal-notifier"                   # macOS notifications
      "kevengoncalves/tap/lig"              # IDE-style autocomplete popup

      # Dev / DevOps
      "gh"                                  # GitHub CLI
      "podman"                              # Docker but secure
      "azure-cli"                           # Talk to ms cloud
      "atlassian/acli/acli"                 # Atlassian client for clankers
      "ariga/tap/atlas"                     # Work made me install it

      # Editors. home/neovim.nix leans on nvim being on PATH.
      "neovim"                              # Umm vim but better

      # Media / Misc
      "mpv"                                 # Emacs multimedia
      "pngpaste"                            # Paste images from clipboard
      "typst"                               # Latex but better

      # Emacs. No args: the formula hardcodes --with-native-compilation=aot,
      # and the icon is picked in home/emacs-plus/build.yml,
      # which the formula reads directly. There is no CLI flag for it.
      "d12frosted/emacs-plus/emacs-plus@30"
    ];

    # GUI apps via casks
    casks = [
      # Editors / IDEs
      "zed"                                 # Goated text editor fr

      # Terminal
      "ghostty"                             # GPU-accelerated terminal

      # AI / Coding tools<D-s>
      "claude-code@latest"                  # Claude CLI
      # Clanker usage bar. brew bundle batches casks into one `brew install`
      # without --cask, and steipete/tap also ships a *formula* named codexbar,
      # so brew installs that and cleanup deletes it. Any cask arg forces the
      # entry out of the batch and onto the plain `brew install --cask` path.
      { name = "steipete/tap/codexbar"; args = { appdir = "/Applications"; }; }

      # Browsers
      "brave-browser"                       # Chromium shromium

      # Containers / DevOps
      "freelens"                            # K8s (ELectron) IDE

      # API / Dev tools
      "bruno"                               # Not Postman

      # Networking
      "tailscale-app"                       # Reach this Mac from anywhere

      # Productivity / Communication
      "raycast"                             # Better Cmd+Space
      "obsidian"                            # Life in markdown
      "nolight132/tap/sonora"               # Music streaming client
      "discord"                             # Eww
      "microsoft-teams"                     # Eww X 2

      # Window management
      "nikitabobko/tap/aerospace"           # MacOS windows manager
    ];

    # Automatically update homebrew and upgrade packages
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      # Anything brew has that is not declared above gets uninstalled on
      # dws, taps included. Keep this file the source of truth.
      #
      # Not via `cleanup = "uninstall"`: this nix-darwin (25.11) turns that
      # into `brew bundle --cleanup`, which Homebrew 6 deprecated and now
      # rejects without `--force-cleanup`. nix-darwin master passes
      # `--force-cleanup` itself; until that lands here, do it by hand.
      cleanup = "none";
      extraFlags = [ "--force-cleanup" ];
    };
  };
}
