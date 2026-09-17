{ pkgs, ... }:

{
  # Neovim comes from Homebrew (darwin/homebrew.nix).
  home.sessionVariables.EDITOR = "nvim";

  home.packages = [
    pkgs.fd # Snacks file finding; ripgrep is in packages.nix.
    pkgs.gopls # Go language server, enabled in init.lua.
  ];

  programs.zsh.shellAliases = {
    vi = "nvim";
    vim = "nvim";
  };

  xdg.configFile."nvim/init.lua".source = ./nvim/init.lua;

  # Native Neovim packages, pinned by Nix and loaded with :packadd.
  xdg.configFile."nvim/pack/nix/opt/gitsigns.nvim".source = pkgs.vimPlugins.gitsigns-nvim;
  xdg.configFile."nvim/pack/nix/opt/nvim-lspconfig".source = pkgs.vimPlugins.nvim-lspconfig;
  xdg.configFile."nvim/pack/nix/opt/snacks.nvim".source = pkgs.vimPlugins.snacks-nvim;
}
