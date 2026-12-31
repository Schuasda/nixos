{ ... }:
{
  home-manager.users.schuasda = {
    programs.zellij = {
      enable = true;
      enableFishIntegration = false;
      enableBashIntegration = true;
      exitShellOnExit = true;
      settings = {
        show_startup_tips = false;
      };
      extraConfig = ''
        keybinds {
            tab {
                unbind "1" "2" "3" "4" "5" "6" "7" "8" "9"
            }
            shared_among "normal" "locked" {
                bind "Ctrl Tab" { GoToNextTab; }
                bind "Ctrl Shift Tab" { GoToPreviousTab; }
                bind "Ctrl 1" { GoToTab 1; }
                bind "Ctrl 2" { GoToTab 2; }
                bind "Ctrl 3" { GoToTab 3; }
                bind "Ctrl 4" { GoToTab 4; }
                bind "Ctrl 5" { GoToTab 5; }
                bind "Ctrl 6" { GoToTab 6; }
                bind "Ctrl 7" { GoToTab 7; }
                bind "Ctrl 8" { GoToTab 8; }
                bind "Ctrl 9" { GoToTab 9; }
            }
        }
      '';
    };
  };
}
