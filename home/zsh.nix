{ config, lib, pkgs, ... }:

{
  # Homebrew and ~/.local/bin on PATH for every zsh, including the
  # non-interactive shells GUI apps and SSH commands spawn (the Herdr iOS app
  # needs herdr-core from ~/.local/bin). Lands in ~/.zshenv via hm-session-vars;
  # initContent below still prepends them for interactive shells.
  home.sessionPath = [
    "/opt/homebrew/bin"
    "/opt/homebrew/sbin"
    "${config.home.homeDirectory}/.local/bin"
  ];

  programs.zsh = {
    enable = true;

    history = {
      size = 10000;
      save = 10000;
      ignoreDups = true;
      ignoreAllDups = true;
      ignoreSpace = true;
      share = true;
    };

    enableCompletion = true;
    syntaxHighlighting.enable = true;

    # Fish-style ghost-text suggestions (the one oh-my-zsh plugin worth keeping)
    autosuggestion.enable = true;

    # Cache compinit — only rebuild once a day
    completionInit = ''
      autoload -Uz compinit
      if [[ -f ~/.zcompdump && $(date +'%j') == $(stat -f '%Sm' -t '%j' ~/.zcompdump 2>/dev/null) ]]; then
        compinit -C
      else
        compinit
      fi
    '';

    initContent = lib.mkMerge [
      # lig (IDE-style completion popup, brew via darwin/homebrew.nix).
      # pre re-execs the shell inside lig's PTY, so it must be the very
      # first thing in .zshrc; post must come after the plugins and prompt.
      # Keep the marker comments, `lig doctor` looks for them. The -x guard
      # keeps shells working before `dws` has installed it.
      (lib.mkOrder 100 ''
        # >>> lig pre >>>
        [[ -x /opt/homebrew/bin/lig ]] && eval "$(/opt/homebrew/bin/lig init zsh pre)"
        # <<< lig pre <<<
      '')

      ''
        # Nix (static, replaces slow `nix-daemon.sh`)
        export __ETC_PROFILE_NIX_SOURCED=1
        export NIX_PROFILES="/nix/var/nix/profiles/default $HOME/.nix-profile"
        export NIX_SSL_CERT_FILE=/nix/var/nix/profiles/default/etc/ssl/certs/ca-bundle.crt
        export XDG_DATA_DIRS="''${XDG_DATA_DIRS:-/usr/local/share:/usr/share}:$HOME/.nix-profile/share:/nix/var/nix/profiles/default/share"
        export PATH="$HOME/.nix-profile/bin:/nix/var/nix/profiles/default/bin:$PATH"

        # BidOne / Cloudflare WARP CA — append the Cloudflare gateway root
        # to a writable copy of certifi's bundle and point az (Python
        # requests) at it. See ~/Work/setup-attempt-2.md step 6.
        export REQUESTS_CA_BUNDLE="$HOME/.config/azure/cacert.pem"

        # Homebrew (static, replaces slow `brew shellenv`)
        export HOMEBREW_PREFIX="/opt/homebrew"
        export HOMEBREW_CELLAR="/opt/homebrew/Cellar"
        export HOMEBREW_REPOSITORY="/opt/homebrew/Library/.homebrew-is-managed-by-nix"
        export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$PATH"
        export MANPATH="/opt/homebrew/share/man:''${MANPATH:-}"
        export INFOPATH="/opt/homebrew/share/info:''${INFOPATH:-}"

        # Add .local/bin to PATH
        export PATH="$HOME/.local/bin:$PATH"

        # Lazy-load NVM from Homebrew on first use
        export NVM_DIR="$HOME/.nvm"
        _load_nvm() {
          unset -f nvm node npm npx
          [ -s "/opt/homebrew/opt/nvm/nvm.sh" ] && \. "/opt/homebrew/opt/nvm/nvm.sh"
          [ -s "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm" ] && \. "/opt/homebrew/opt/nvm/etc/bash_completion.d/nvm"
        }
        nvm()  { _load_nvm && nvm  "$@"; }
        node() { _load_nvm && node "$@"; }
        npm()  { _load_nvm && npm  "$@"; }
        npx()  { _load_nvm && npx  "$@"; }

        # Up/down arrow history search (replaces oh-my-zsh default)
        bindkey '^[[A' history-search-backward
        bindkey '^[[B' history-search-forward

        # Colored man pages (replaces oh-my-zsh colored-man-pages plugin)
        export LESS_TERMCAP_mb=$'\e[1;31m'
        export LESS_TERMCAP_md=$'\e[1;36m'
        export LESS_TERMCAP_me=$'\e[0m'
        export LESS_TERMCAP_se=$'\e[0m'
        export LESS_TERMCAP_so=$'\e[1;44;33m'
        export LESS_TERMCAP_ue=$'\e[0m'
        export LESS_TERMCAP_us=$'\e[1;32m'

      ''

      (lib.mkOrder 2000 ''
        # >>> lig post >>>
        [[ -x /opt/homebrew/bin/lig ]] && eval "$(/opt/homebrew/bin/lig init zsh post)"
        # <<< lig post <<<
      '')
    ];

    shellAliases = {
      # Git aliases (replaces oh-my-zsh git plugin)
      glog = "git log --oneline --decorate --graph";

      # Home Manager aliases
      hms = "nix run home-manager/master -- switch --flake ~/.config/home-manager";
      hmu = "cd ~/.config/home-manager && nix flake update && nix run home-manager/master -- switch --flake ~/.config/home-manager";

      # Darwin/System aliases
      dws = "sudo -E nix run nix-darwin -- switch --flake ~/.config/home-manager#my-mac";
      dwu = "cd ~/.config/home-manager && nix flake update && sudo -E nix run nix-darwin -- switch --flake ~/.config/home-manager#my-mac";

      # Combined update
      nxu = "cd ~/.config/home-manager && nix flake update && nix run home-manager/master -- switch --flake ~/.config/home-manager && sudo -E nix run nix-darwin -- switch --flake ~/.config/home-manager#my-mac";

      # Edit flake
      nxe = "nvim ~/.config/home-manager/";

      # Ghostty
      ghostty = "/Applications/Ghostty.app/Contents/MacOS/ghostty";

      # Claude Code — auto-accept file edits, still prompt for Bash/risky tools
      claude = "claude --permission-mode acceptEdits";

      # Claude Code — skip ALL permission prompts (YOLO mode)
      yolo = "claude --dangerously-skip-permissions";
    };
  };

  # Fast prompt (replaces oh-my-zsh robbyrussell theme)
  programs.starship = {
    enable = true;
    enableZshIntegration = true;
  };

  xdg.configFile."starship.toml".source = ./starship/starship.toml;

  # Smart cd (replaces oh-my-zsh z plugin)
  programs.zoxide = {
    enable = true;
    enableZshIntegration = true;
  };
}
