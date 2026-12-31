{ pkgs, inputs, ... }:
let
  openCodium = pkgs.writeShellScript "yazi-open-codium" ''
    export PATH="${
      pkgs.lib.makeBinPath [
        pkgs.bash
        pkgs.util-linux
      ]
    }:$PATH"
    ${builtins.readFile ./open-codium.sh}
  '';
  openTerminal = pkgs.writeShellScript "yazi-open-terminal" (builtins.readFile ./open-terminal.sh);
  kittyTerminalExec = pkgs.writeShellScriptBin "xdg-terminal-exec" ''
    unset ZELLIJ ZELLIJ_SESSION_NAME ZELLIJ_PANE_ID
    exec kitty -- "$@"
  '';
  openWithRofi = pkgs.writeShellScript "yazi-open-with-rofi" ''
    export PATH="${
      pkgs.lib.makeBinPath [
        pkgs.bash
        pkgs.glib
        pkgs.gawk
        pkgs.findutils
        pkgs.coreutils
        pkgs.rofi
      ]
    }:$PATH:${kittyTerminalExec}/bin"
    ${builtins.readFile ./open-with-rofi.sh}
  '';
in
{
  # imports = [
  #   (inputs.nix-yazi-plugins.packages.${pkgs.stdenv.hostPlatform.system}.homeManagerModules.default)
  # ];
  home-manager.users.schuasda = {
    programs.yazi = {
      enable = true;
      package = pkgs.unstable.yazi;
      enableFishIntegration = true;
      shellWrapperName = "y";
      initLua = ./init.lua;

      plugins = with pkgs.unstable.yaziPlugins; {
        git = git;
        lazygit = lazygit;
        mount = mount;
        ouch = ouch;
        system-clipboard =
          inputs.nix-yazi-plugins.packages.${pkgs.stdenv.hostPlatform.system}.system-clipboard;
        bunny = "${inputs.bunny-yazi}";
        rich-preview = rich-preview;
      };

      extraPackages = with pkgs; [
        rich-cli
      ];

      settings = {

        opener = {
          edit = [
            {
              run = "nvim %s";
              block = true;
            }
          ];

          open = [
            {
              run = "xdg-open %s1";
              desc = "Open";
              for = "linux";
            }
            {
              run = "zathura %s";
              orphan = true;
              desc = "Open with Zathura";
            }
            {
              run = "okular %s";
              orphan = true;
              desc = "Open with Okular";
            }
          ];

          extract = [
            {
              run = "ouch d -y %*";
              desc = "Extract here with ouch";
              for = "windows";
            }
            {
              run = "ouch d -y %s";
              desc = "Extract here with ouch";
              for = "unix";
            }
          ];

          codium = [
            {
              run = "${openCodium} %s1";
              block = true;
              desc = "Open folder in Codium";
            }
          ];

          choose = [
            {
              run = "${openWithRofi} %s";
              orphan = true;
              desc = "Open with… (rofi)";
            }
          ];
        };

        open = {
          rules = [
            # Folder
            {
              url = "*/";
              use = [
                "edit"
                "codium"
                "open"
                "choose"
                "reveal"
              ];
            }
            # Text
            {
              mime = "text/*";
              use = [
                "edit"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # Image
            {
              mime = "image/*";
              use = [
                "open"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # Media
            {
              mime = "{audio,video}/*";
              use = [
                "play"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # Archive
            {
              mime = "application/{zip,rar,7z*,tar,gzip,xz,zstd,bzip*,lzma,compress,archive,cpio,arj,xar,ms-cab*}";
              use = [
                "extract"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # JSON
            {
              mime = "application/{json,ndjson}";
              use = [
                "edit"
                "codium"
                "choose"
                "reveal"
              ];
            }
            {
              mime = "*/javascript";
              use = [
                "edit"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # Empty file
            {
              mime = "inode/empty";
              use = [
                "edit"
                "codium"
                "choose"
                "reveal"
              ];
            }
            # Virtual file system
            {
              mime = "vfs/{absent,stale}";
              use = [ "download" ];
            }
            # Fallback
            {
              url = "*";
              use = [
                "open"
                "codium"
                "choose"
                "reveal"
              ];
            }
          ];
        };

        plugin.prepend_previewers = [
          {
            url = "*.csv";
            run = "rich-preview";
          } # for csv files
          {
            url = "*.md";
            run = "rich-preview";
          } # for markdown (.md) files
          {
            url = "*.rst";
            run = "rich-preview";
          } # for restructured text (.rst) files
          {
            url = "*.ipynb";
            run = "rich-preview";
          } # for jupyter notebooks (.ipynb)
          {
            url = "*.json";
            run = "rich-preview";
          } # for json (.json) files
          {
            url = "*.lang_type";
            run = "rich-preview";
          } # for particular language files eg. .py, .go., .lua, etc.
          {
            id = "ouch";
            mime = "application/{*zip,tar,bzip2,7z*,rar,xz,zstd,java-archive}";
            run = "ouch";
          }
        ];

        plugin.prepend_fetchers = [
          {
            id = "git";
            url = "*";
            run = "git";
            group = "git";
          }
          {
            id = "git";
            url = "*/";
            run = "git";
            group = "git";
          }
        ];
      };

      keymap = {
        mgr.prepend_keymap = [
          # general keymaps
          {
            on = "<C-h>";
            run = "tab_switch -1 --relative";
            desc = "Switch to previous tab";
          }
          {
            on = "<C-l>";
            run = "tab_switch 1 --relative";
            desc = "Switch to next tab";
          }
          {
            on = [
              "g"
              "t"
            ];
            run = "shell --orphan -- ${openTerminal}";
            desc = "Open new Zellij tab or terminal in current directory";
          }
          {
            on = [
              "g"
              "T"
            ];
            run = "shell --orphan -- '${openTerminal} --new-window'";
            desc = "Open new terminal window (with Zellij) in current directory";
          }
          {
            on = "<C-t>";
            run = "tab_create ~/.local/share/Trash/files";
            desc = "Open trash in a new tab";
          }
          {
            on = "S";
            run = "search --via=rga";
            desc = "Search files by content via ripgrep";
          }

          # plugins
          {
            on = "Z";
            run = "plugin fzf";
            desc = "Jump to a file/directory via fzf";
          }
          {
            on = "z";
            run = "plugin zoxide";
            desc = "Jump to a directory via zoxide";
          }
          ## bunny (bookmarks)
          {
            on = "b";
            run = "plugin bunny";
            desc = "Start bunny.yazi";
          }
          {
            on = "B";
            run = "plugin bunny fuzzy";
            desc = "Start bunny.yazi fuzzy search";
          }

          {
            run = "plugin lazygit";
            on = [
              "g"
              "i"
            ];
            desc = "run lazygit";
          }
          {
            run = "plugin mount";
            on = [
              "M"
              "x"
            ];
            desc = "Mount external filesystems";
          }
          {
            run = "plugin gvfs -- select-then-mount ";
            on = [
              "M"
              "m"
            ];
            desc = "Mount with GVFS";
          }
          {
            run = "plugin gvfs -- select-then-mount --jump";
            on = [
              "M"
              "M"
            ];
            desc = "Mount and jump with GVFS";
          }
          {
            on = [
              "M"
              "a"
            ];
            run = "plugin gvfs -- add-mount";
            desc = "Add a GVFS mount URI";
          }
          {
            on = [
              "M"
              "u"
            ];
            run = "plugin gvfs -- select-then-unmount --eject";
            desc = "Select device then eject";
          }
          {
            on = [
              "M"
              "e"
            ];
            run = "plugin gvfs -- edit-mount";
            desc = "Edit a GVFS mount URI";
          }
          {
            on = [
              "M"
              "r"
            ];
            run = "plugin gvfs -- remove-mount";
            desc = "Remove a GVFS mount URI";
          }
          {
            on = [
              "g"
              "m"
            ];
            run = "plugin gvfs -- jump-to-device";
            desc = "Select device then jump to its mount point";
          }
          {
            on = [
              "<C-y>"
            ];
            run = "plugin system-clipboard";
            desc = "Copy selection to system clipboard";
          }
        ];
      };
    };
  };
}
