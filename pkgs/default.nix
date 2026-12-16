# Custom packages, that can be defined similarly to ones from nixpkgs
# You can build them using 'nix build .#example'
pkgs: {
  ml4w-dotfiles = pkgs.callPackage ./ml4w/dotfiles.nix { };
  ml4w-quickshell = pkgs.callPackage ./ml4w/quickshell.nix { };
  ml4w-sync = pkgs.callPackage ./ml4w/sync.nix { };
  update-ml4w = pkgs.callPackage ./ml4w/update.nix { };
}
