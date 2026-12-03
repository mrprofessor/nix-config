{ config, pkgs, ... }:

{
  # Herdr app (herdr-app). Live files: the app reloads them on change.
  xdg.configFile."herdr-app/settings.json".source = ./herdr-app/settings.json;
  xdg.configFile."herdr-app/keys.json".source = ./herdr-app/keys.json;
  xdg.configFile."herdr-app/themes/dracula.json".source = ./herdr-app/themes/dracula.json;
  xdg.configFile."herdr-app/mods/close-tab/mod.json".source = ./herdr-app/mods/close-tab/mod.json;
  xdg.configFile."herdr-app/mods/close-tab/main.js".source = ./herdr-app/mods/close-tab/main.js;
  xdg.configFile."herdr-app/themes/catppuccin-latte.json".source = ./herdr-app/themes/catppuccin-latte.json;
}
