{
  inputs,
  # outputs,
  # lib,
  # config,
  pkgs,
  ...
}:
{
  imports = [
    # Include the results of the hardware scan.
    # <nixos-hardware/framework/16-inch/7040-amd>
    # <home-manager/nixos>
    ./hardware-configuration.nix

    ../modules/nixos/default.nix

    ./hypr.nix
    # ./kde.nix

    ./packages.nix

    ../home-manager/home.nix
    inputs.home-manager.nixosModules.home-manager
  ];

  nix = {
    settings = {
      experimental-features = [ "nix-command flakes" ];
      trusted-users = [ "schuasda" ];

      substituters = [ "https://hyprland.cachix.org" ];
      trusted-substituters = [ "https://hyprland.cachix.org" ];
      trusted-public-keys = [ "hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc=" ];
    };

    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 7d";
    };
  };

  # Bootloader.
  boot = {
    loader = {
      efi = {
        canTouchEfiVariables = true;
        # assuming /boot is the mount point of the  EFI partition in NixOS (as the installation section recommends).
        efiSysMountPoint = "/boot";
      };
      grub = {
        # despite what the configuration.nix manpage seems to indicate,
        # as of release 17.09, setting device to "nodev" will still call
        # `grub-install` if efiSupport is true
        # (the devices list is not used by the EFI grub install,
        # but must be set to some value in order to pass an assert in grub.nix)
        devices = [ "nodev" ];
        efiSupport = true;
        enable = true;
        # set $FS_UUID to the UUID of the EFI partition
        extraEntries = ''
          menuentry "Windows" {
            insmod part_gpt
            insmod fat
            insmod search_fs_uuid
            insmod chain
            search --fs-uuid --set=root $FS_UUID
            chainloader /EFI/Microsoft/Boot/bootmgfw.efi
          }
        '';
      };
    };

    kernelPackages = pkgs.linuxPackages_zen;
    # kernelParams = [ "amdgpu.dcfeatures=0x2" ];
    resumeDevice = "/dev/disk/by-uuid/e7721dd9-37bd-42f3-a895-1d1005fe5f91";
    kernelParams = [
      "resume_offset=135481344"
      "secretmen.enable=0"
    ];
  };

  services = {
    gvfs.enable = true;
    udisks2.enable = true;
    power-profiles-daemon.enable = true;
    logrotate.checkConfig = false;
    timesyncd.enable = true;
    fwupd.enable = true;
    fprintd.enable = true;
    envfs.enable = true;
    flatpak.enable = true;
    pulseaudio.enable = false;
    getty.autologinUser = "schuasda";
    logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
    playerctld.enable = true;

    resolved = {
      enable = true;
      #    dnssec = "true";
      #    domains = [ "~." ];
      #    fallbackDns = [
      #      "1.1.1.1#one.one.one.one"
      #      "1.0.0.1#one.one.one.one"
      #    ];
      #    dnsovertls = "true";
    };

    xserver.videoDrivers = [
      "displaylink"
      # "modesetting"
    ];

    keyd = {
      enable = true;
      keyboards = {
        default = {
          ids = [ "*" ];
          settings = {
            # Remap Capslock to Esc on click and Ctrl on hold. Map L_Ctrl+Capslock to still toggle Capslock
            main = {
              capslock = "overload(control, esc)";
            };
            "control:C" = {
              capslock = "capslock";
            };
          };
        };
      };
    };

    printing = {
      enable = true;
      drivers = [ pkgs.gutenprint ];
    };

    avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };

    pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      # use the example session manager (no others are packaged yet so this is enabled by default,
      # no need to redefine it in your config for now)
      #media-session.enable = true;
    };

    displayManager.sddm = {
      enable = false;
      wayland.enable = true;

      # autoLogin = {
      #   enable = false;
      #   user = "schuasda";
      # };
    };

    udev.extraRules = ''
      ACTION=="add", SUBSYSTEM=="usb", DRIVERS=="usb", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0018", ATTR{power/wakeup}="disabled", ATTR{driver/1-1.1.1.4/power/wakeup}="disabled"
      ACTION=="add", SUBSYSTEM=="usb", DRIVERS=="usb", ATTRS{idVendor}=="32ac", ATTRS{idProduct}=="0014", ATTR{power/wakeup}="disabled", ATTR{driver/1-1.1.1.4/power/wakeup}="disabled"
    '';

    tailscale = {
      enable = true;
    };
  };

  systemd = {
    # Systemd-timers
    timers."downloads-cleanup" = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "weekly";
        Persistent = true;
        Unit = "downloads-cleanup.service";
      };
    };

    # Systemd-services
    services."downloads-cleanup" = {
      script = ''
        		find ~/Downloads/ -type f -mtime +60 -delete
        		find ~/Downloads/ -type d -empty -delete
        	  '';
      serviceConfig = {
        Type = "oneshot";
        User = "schuasda";
      };
    };

    sleep.settings.Sleep = {
      HibernateDelaySec = "30m"; # adjust as needed (e.g. "1h", "2h")
    };
  };

  networking = {
    hostName = "SchuasdaNix";
    networkmanager = {
      enable = true;
    };

    firewall = {
      enable = true;
      checkReversePath = false;
      allowedUDPPorts = [ 51820 ]; # Clients and peers can use the same port, see listenport
      allowedTCPPortRanges = [
        {
          from = 1714;
          to = 1764;
        } # KDE Connect
      ];
      allowedUDPPortRanges = [
        {
          from = 1714;
          to = 1764;
        } # KDE Connect
      ];
    };

    wireguard = {
      enable = true;
    };
  };

  hardware = {
    # Enable bluetooth
    bluetooth = {
      enable = true; # enables support for Bluetooth
      powerOnBoot = true; # powers up the default Bluetooth controller on boot
    };

    graphics = {
      enable = true;
    };
  };

  # Set your time zone.
  time.timeZone = "Europe/Berlin";

  # Select internationalisation properties.
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "de_DE.UTF-8";
      LC_IDENTIFICATION = "de_DE.UTF-8";
      LC_MEASUREMENT = "de_DE.UTF-8";
      LC_MONETARY = "de_DE.UTF-8";
      LC_NAME = "de_DE.UTF-8";
      LC_NUMERIC = "de_DE.UTF-8";
      LC_PAPER = "de_DE.UTF-8";
      LC_TELEPHONE = "de_DE.UTF-8";
      LC_TIME = "de_DE.UTF-8";
    };
  };

  # Configure console keymap0
  console.keyMap = "de";

  security = {
    rtkit.enable = true;
    polkit = {
      enable = true;
      extraConfig = ''
        // Allow users in the 'plugdev' group to mount hardware devices without authentication
        // in headless (non-active console) sessions.
        // Change the plugdev group name to what you want.
        polkit.addRule(function(action, subject) {
            if ((action.id == "org.freedesktop.udisks2.filesystem-mount" ||
                 action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
                 action.id == "org.freedesktop.udisks2.filesystem-mount-other-seat") &&
                subject.isInGroup("plugdev"))
            {
                return polkit.Result.YES;
            }
        });
      '';
    };
  };

  # Enable installation of programs with unfree an licnese.
  nixpkgs.config = {
    allowUnfree = true;
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.schuasda = {
    isNormalUser = true;
    shell = pkgs.fish;
    description = "Simon Lehmair";
    extraGroups = [
      "wheel"
      "input"
      "networkmanager"
      "video"
      "gamemode"
      "wireshark"
      "container"
      "podman"
      "plugdev"
    ];
    subUidRanges = [
      {
        startUid = 100000;
        count = 65536;
      }
    ];
    subGidRanges = [
      {
        startGid = 100000;
        count = 65536;
      }
    ];
  };

  # Configure other environment parameters
  environment = {
    etc = {
      # touchpad palm rejection
      "libinput/local-overrides.quirks".text = ''
        	  [Keyboard]
        	  MatchUdevType=keyboard
        	  MatchName=Framework Laptop 16 Keyboard Module - ANSI Keyboard
        	  AttrKeyboardIntegration=internal
        	'';

      # Link ca-bundle to the standard path that pre-built OpenSSL/Python binaries expect
      "ssl/cert.pem".source = "${pkgs.cacert}/etc/ssl/certs/ca-bundle.crt";
    };

    sessionVariables = {
      SSL_CERT_FILE = "/etc/ssl/certs/ca-bundle.crt";
    };

    localBinInPath = true;

    shellAliases = {
      ll = "ls -l";
      la = "ls -la";
    };
  };

  programs = {
    nix-ld.enable = true;
    fish.enable = true;
  };

  virtualisation = {
    podman = {
      enable = true;
    };
    containers.registries.settings = {
      registry = [
        { location = "docker.io"; }
      ];
    };
  };

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 32 * 1024; # 32 GiB in MiB (match your 32 GB RAM)
    }
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "23.11";
}
