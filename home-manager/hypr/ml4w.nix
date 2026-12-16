{ ... }:
{
  programs.ml4w = {
    enable = true;

    exclude = [
      "bashrc"
      "zshrc"
      "fish"
      "fastfetch"
      "kitty/kitty.conf"
      "ohmyposh"
      "hypr/hypridle.conf"
    ];

    customHyprlandModules = {
      autostart = ./custom/autostart.lua;
      gestures = ./custom/gestures.lua;
      keybinding = ./custom/keybinding.lua;
      layout = ./custom/layout.lua;
      monitors = ./custom/monitors.lua;
      windows = ./custom/windows.lua;
      workspaces = ./custom/workspaces.lua;
    };

    overrides = {
      "hypr/input.lua" = ./input.lua;
      "hypr/hyprlock.conf" = ./hyprlock.conf;
      "waybar/themes/ml4w-minimal/config-custom" = ./waybar/config-custom;
    };

    settings = {
      "browser.sh" = "zen-beta\n";
      "calculator.sh" = "qalculate-qt\n";
      "launcher" = "rofi\n";
      "rofi-border.rasi" = "* { border-width: 1px; }\n";
      "statusbar" = "waybar\n";
      "walker-theme" = "glass\n";
      "wallpaper-effect" = "off\n";
      "waybar-theme.sh" = "/ml4w-minimal;/ml4w-minimal\n";
      "waybar_quicklinks.sh" = "False\n";
      "waybar_taskbar.sh" = "False\n";
      "waybar_window.sh" = "False\n";
    };
  };
}
