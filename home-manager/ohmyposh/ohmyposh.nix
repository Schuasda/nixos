{ ... }:
{
  # imports = [
  #   (inputs.nix-yazi-plugins.packages.${pkgs.stdenv.hostPlatform.system}.homeManagerModules.default)
  # ];
  home-manager.users.schuasda = {
    programs.oh-my-posh = {
      enable = true;
      enableFishIntegration = true;
      enableBashIntegration = true;
      configFile = ./zen.toml;
    };
  };
}
