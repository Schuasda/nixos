{
  ...
}:
{
  imports = [
    ./hypridle.nix
    ./ml4w.nix
  ];

  # Hyprland binary & UWSM session are managed at the NixOS level (nixos/hypr.nix);
  # ML4W + custom overrides are configured in home-manager/hypr/ml4w.nix.
  wayland.windowManager.hyprland = {
    configType = "lua";
    enable = false;

    systemd = {
      enable = false;
      variables = [ "--all" ];
    };

    plugins = [
    ];
    extraConfig = ''
      ${builtins.readFile ./hyprland.lua}
    '';
  };

  services = {
    hyprpolkitagent = {
      enable = true;
    };
  };
}
