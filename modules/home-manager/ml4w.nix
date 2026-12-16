{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.ml4w;

  sortedCustomModules = builtins.sort builtins.lessThan (
    builtins.attrNames cfg.customHyprlandModules
  );

  useWaybar = lib.trim (cfg.settings.statusbar or "") == "waybar";

  effectiveExclude = lib.unique (
    cfg.exclude
    ++ map (name: "ml4w/settings/${name}") (builtins.attrNames cfg.settings)
    ++ builtins.attrNames cfg.overrides
    ++ lib.optionals useWaybar [ "ml4w/settings/waybar-disabled" ]
  );

  pathOrText = val: if builtins.isPath val then { source = val; } else { text = val; };
in
{
  options.programs.ml4w = {
    enable = lib.mkEnableOption "ML4W Hyprland dotfiles";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../../pkgs/ml4w/dotfiles.nix { };
      description = "Patched ML4W dotfiles derivation.";
    };

    syncPackage = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ../../pkgs/ml4w/sync.nix { };
      description = "Activation helper that symlinks managed files and seeds mutable files.";
    };

    exclude = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "bashrc"
        "zshrc"
      ];
      description = "Relative paths under ~/.config (or .local/...) managed elsewhere.";
    };

    mutablePatterns = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "ml4w/settings/*"
        "ml4w/colors/*"
        "ml4w-dotfiles-settings/*"
        "hypr/monitors.lua"
        "hypr/input.lua"
        "hypr/gestures.lua"
        "hypr/workspaces.lua"
        "hypr/hyprland-gui.lua"
        "hypr/hyprpaper.conf"
        "hypr/hyprsunset.conf"
        "hypr/hyprtoolkit.conf"
        "hypr/colors*"
        "hypr/conf/animation.lua"
        "hypr/conf/decoration.lua"
        "hypr/conf/environment.lua"
        "hypr/conf/keybinding.lua"
        "hypr/conf/layout.lua"
        "hypr/conf/monitor.lua"
        "hypr/conf/window.lua"
        "hypr/conf/windowrule.lua"
        "hypr/conf/workspace.lua"
        "gtk-3.0/colors.css"
        "gtk-3.0/settings.ini"
        "gtk-4.0/colors.css"
        "gtk-4.0/settings.ini"
        "xsettingsd/xsettingsd.conf"
        "waypaper/config.ini"
        "waybar/themes/*/config"
        "btop/themes/matugen.theme"
        "ohmyposh/EDM115-newline.omp.json"
        "*/colors.*"
        "*/colors.json"
      ];
      description = "Glob patterns seeded once as writable files so ML4W/Matugen/GUI apps can mutate them.";
    };

    customHyprlandLua = lib.mkOption {
      type = lib.types.lines;
      default = "";
      description = "Written declaratively to ~/.config/hypr/custom.lua (auto-loaded by ML4W's hyprland.lua).";
    };

    customHyprlandModules = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.path lib.types.lines);
      default = { };
      description = "Modular Lua overrides written to ~/.config/hypr/conf/custom/<name>.lua and loaded deterministically via conf/custom.lua.";
    };

    settings = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = { };
      description = "Declarative ML4W settings written to ~/.config/ml4w/settings/<name> and auto-excluded from ml4w-sync.";
    };

    executableSettings = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "bluetooth.sh"
        "browser.sh"
        "calculator.sh"
        "editor.sh"
        "email"
        "emojipicker.sh"
        "filemanager"
        "hyprpicker.sh"
        "installupdates.sh"
        "networkmanager.sh"
        "software.sh"
        "systemmonitor"
        "system-monitor.sh"
        "terminal.sh"
      ];
      description = "Settings keys under ~/.config/ml4w/settings/ that must have the executable bit set.";
    };

    overrides = lib.mkOption {
      type = lib.types.attrsOf (lib.types.either lib.types.path lib.types.str);
      default = { };
      description = "Arbitrary config overrides relative to ~/.config (written via xdg.configFile and auto-excluded from ml4w-sync).";
    };

    bootstrapWallpaper = lib.mkOption {
      type = lib.types.nullOr lib.types.path;
      default = null;
      description = "Optional wallpaper path seeded for matugen on first run if colors are missing.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = lib.mkMerge [
      (lib.mkIf (cfg.customHyprlandModules != { }) {
        "hypr/conf/custom.lua".text =
          lib.concatMapStringsSep "\n" (name: ''load_variant("${name}", "custom")'') sortedCustomModules
          + "\n";
        "hypr/custom.lua".text =
          ''require("conf.custom")''
          + "\n"
          + lib.optionalString (cfg.customHyprlandLua != "") ("\n" + cfg.customHyprlandLua);
      })
      (lib.mkIf (cfg.customHyprlandModules == { } && cfg.customHyprlandLua != "") {
        "hypr/custom.lua".text = cfg.customHyprlandLua;
      })
      (lib.mapAttrs' (
        name: val: lib.nameValuePair "hypr/conf/custom/${name}.lua" (pathOrText val)
      ) cfg.customHyprlandModules)
      (lib.mapAttrs' (
        name: text:
        lib.nameValuePair "ml4w/settings/${name}" {
          inherit text;
          executable = lib.elem name cfg.executableSettings;
        }
      ) cfg.settings)
      (lib.mapAttrs' (relPath: val: lib.nameValuePair relPath (pathOrText val)) cfg.overrides)
    ];

    home.activation.ml4wSync = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      dry_run_flag=""
      if [ -n "''${DRY_RUN:-}" ]; then
        dry_run_flag="--dry-run"
      fi
      ${cfg.syncPackage}/bin/ml4w-sync \
        $dry_run_flag \
        --src "${cfg.package}/share/ml4w" \
        --dest "${config.xdg.configHome}" \
        --local-dest "${config.home.homeDirectory}/.local" \
        --state "${config.xdg.stateHome}/ml4w-nix" \
        ${lib.concatMapStringsSep " " (p: "--exclude ${lib.escapeShellArg p}") effectiveExclude} \
        ${lib.concatMapStringsSep " " (p: "--mutable ${lib.escapeShellArg p}") cfg.mutablePatterns}
      ${lib.optionalString useWaybar ''
        if [ -z "$dry_run_flag" ]; then
          rm -f "${config.xdg.configHome}/ml4w/settings/waybar-disabled"
        fi
      ''}
      ${lib.optionalString (cfg.bootstrapWallpaper != null) ''
        if [ -z "$dry_run_flag" ] && [ ! -f "${config.xdg.cacheHome}/ml4w/hyprland-dotfiles/current_wallpaper" ]; then
          mkdir -p "${config.xdg.cacheHome}/ml4w/hyprland-dotfiles"
          printf '%s\n' "${cfg.bootstrapWallpaper}" > "${config.xdg.cacheHome}/ml4w/hyprland-dotfiles/current_wallpaper"
        fi
      ''}
    '';
  };
}
