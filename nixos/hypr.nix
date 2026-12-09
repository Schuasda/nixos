{
  inputs,
  pkgs ? import <nixpkgs> { },
  ...
}:
{
  # Enable Hyprland Desktop Environment.

  # services.displayManager.sddm.enable = true;
  # services.displayManager.sddm.wayland.enable = true;

  programs = {
    hyprland = {
      enable = true;
      package = inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.hyprland;
      portalPackage =
        inputs.hyprland.packages.${pkgs.stdenv.hostPlatform.system}.xdg-desktop-portal-hyprland;
      withUWSM = true; # recommended for most users
      xwayland.enable = true; # Xwayland can be disabled.
    };
    uwsm = {
      enable = true;
      waylandCompositors = {
        hyprland = {
          prettyName = "Hyprland";
          comment = "Hyprland compositor managed by UWSM";
          binPath = "/run/current-system/sw/bin/Hyprland";
        };
      };
    };
    seahorse.enable = true;
    hyprlock = {
      enable = true;
      package = inputs.hyprlock.packages.${pkgs.stdenv.hostPlatform.system}.hyprlock;
    };
  };

  services = {
    gnome = {
      gnome-keyring.enable = true;
      # Gnome online accounts (Google Drive, Nextcloud, etc.)
      gnome-online-accounts.enable = true;
    };
    dbus.packages = [
      pkgs.gnome-keyring
      pkgs.gcr_4
    ];
    xserver.displayManager.sessionCommands = ''
      eval $(gnome-keyring-daemon --start --daemonize --components=ssh,secrets)
      export SSH_AUTH_SOCK
    '';
    hypridle = {
      enable = true;
      package = inputs.hypridle.packages.${pkgs.stdenv.hostPlatform.system}.hypridle;
    };
    upower = {
      enable = true;
      usePercentageForPolicy = true;
      percentageLow = 15;
      percentageCritical = 8;
      percentageAction = 5;
      criticalPowerAction = "Hibernate";
    };
  };
  # enable the graphical frontend for managing

  security.pam.services = {
    # greetd.enableGnomeKeyring = true;
    # greetd-password.enableGnomeKeyring = true;
    login.enable = true;
    login.enableGnomeKeyring = true;
    login.fprintAuth = true;
    hyprlock.enableGnomeKeyring = true;
    polkit-1.fprintAuth = true;
  };

  systemd = {
    packages = with pkgs; [
      hyprpolkitagent
      swaynotificationcenter
    ];
    user.services.hyprpolkitagent = {
      wantedBy = [ "graphical-session.target" ];
      wants = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
    };
  };

  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-termfilechooser
      pkgs.xdg-desktop-portal-gtk
    ];
    config.common = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
    };
  };

  environment.sessionVariables = {
    QML2_IMPORT_PATH = "${pkgs.kdePackages.qt5compat}/lib/qt-6/qml";
  };

  deskenv.packages = with pkgs; [
    hyprpolkitagent
    hyprls

    dunst
    nautilus
    kdePackages.dolphin

    # ml4w dependencies
    killall
    quickshell
    kdePackages.qt5compat
    oh-my-posh
    awww
    pywal
    matugen
    hyprsunset
    tesseract
    kora-icon-theme
    wget
    curl
    unzip
    gum
    rsync
    figlet
    loupe
    xdg-user-dirs
    hyprland
    hyprpaper
    hyprlock
    hypridle
    hyprpicker
    libnotify
    inotify-tools
    fastfetch
    eza
    python313Packages.pip
    pipx
    python313Packages.pygobject3
    python313Packages.screeninfo
    tumbler
    brightnessctl
    wl-clipboard
    networkmanagerapplet
    imagemagick
    jq
    xclip
    pinta
    neovim
    btop
    blueman
    grim
    grimblast
    slurp
    cliphist
    nwg-look
    qt6Packages.qt6ct
    unstable.waybar
    rofi
    walker
    elephant
    polkit_gnome
    gnome-themes-extra
    zsh
    zsh-completions
    fzf
    pavucontrol
    papirus-icon-theme
    kdePackages.breeze
    flatpak
    swaynotificationcenter
    gvfs
    udiskie
    wlogout
    waypaper
    bibata-cursors
    nwg-dock-hyprland
    pywalfox-native
    vlc
    colloid-icon-theme
  ];

  fonts.packages = with pkgs; [
    font-awesome
    fira-code
    nerd-fonts.fira-code
    fira-sans
    nerd-fonts.jetbrains-mono
    jetbrains-mono
    noto-fonts-color-emoji
    material-icons
    material-symbols
  ];
}
