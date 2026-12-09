{
  config,
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  unstable = import <unstable> {
    config = {
      allowUnfree = true;
    };
  };
in
{
  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    # displaylink
    # neovim
    zoxide
    wget
    zip
    unzip
    rsync
    cheese
    thunderbird
    gcc
    gdb
    fprintd
    nix-update
    htop
    gparted
    gh
    # touchegg
    grub2

    mesa
    libGLU
    libsecret

    bitwarden-desktop
    wireguard-ui
  ];

  nixpkgs.config.permittedInsecurePackages = [
    "electron-39.8.10"
    "pnpm-10.29.2"
  ];

  users.users.schuasda.packages =
    # with pkgs;
    [
    ]
    ++ config.deskenv.packages;

  programs = {
    firefox = {
      enable = true;
    };

    localsend = {
      enable = true;
      openFirewall = true;
    };

    bash = {
      interactiveShellInit = ''
        	    if [[ $(${pkgs.procps}/bin/ps --no-header --pid=$PPID --format=comm) != "fish" && -z ''${BASH_EXECUTION_STRING} ]]
        	    then
        	      shopt -q login_shell && LOGIN_OPTION='--login' || LOGIN_OPTION=""
        	      exec ${pkgs.fish}/bin/fish $LOGIN_OPTION
        	    fi
      '';

    };

    steam = {
      enable = true;
      protontricks.enable = true;
      remotePlay.openFirewall = true; # Open ports in the firewall for Steam Remote Play
      dedicatedServer.openFirewall = true; # Open ports in the firewall for Source Dedicated Server
    };

    gamemode = {
      enable = true;
      settings.general.inhibit_screensaver = 0;
    };

    ausweisapp = {
      enable = true;
      openFirewall = true;
    };

    wireshark = {
      enable = true;
      package = pkgs.wireshark;
    };
  };

  services = {
    ollama = {
      enable = false;
      loadModels = [ "deepseek-r1:8b" ];
    };

    open-webui = {
      enable = false;
      package = unstable.open-webui;
    };
  };

}
