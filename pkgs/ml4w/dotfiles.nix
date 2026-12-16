{
  stdenvNoCC,
  lib,
  fetchzip,
  bash,
  python3,
  coreutils,
}:

let
  source = builtins.fromJSON (builtins.readFile ./sources.json);
  pythonEnv = python3.withPackages (ps: [
    ps.pygobject3
    ps.screeninfo
  ]);
in
stdenvNoCC.mkDerivation {
  pname = "ml4w-dotfiles";
  version = lib.removePrefix "v" source.tag;

  src = fetchzip {
    inherit (source) url hash;
  };

  # Used by patchShebangs --host to rewrite /bin/bash and /usr/bin/env python3 into /nix/store
  buildInputs = [
    bash
    pythonEnv
    coreutils
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    if [ -d "dotfiles/.config" ]; then
      DOTS="dotfiles"
    elif [ -d "share/dotfiles/.config" ]; then
      DOTS="share/dotfiles"
    else
      echo "ERROR: Could not locate .config payload in upstream archive (${source.tag})" >&2
      exit 1
    fi

    mkdir -p "$out/share/ml4w"
    cp -r "$DOTS/.config" "$out/share/ml4w/config"
    chmod -R u+w "$out/share/ml4w/config"

    if [ -d "$DOTS/.local" ]; then
      cp -r "$DOTS/.local" "$out/share/ml4w/local"
      chmod -R u+w "$out/share/ml4w/local"
    fi

    # Avoid spawning a duplicate hypridle when systemd services.hypridle is active
    if [ -f "$out/share/ml4w/config/hypr/conf/autostart.lua" ]; then
      substituteInPlace "$out/share/ml4w/config/hypr/conf/autostart.lua" \
        --replace-quiet 'hl.exec_cmd("hypridle")' 'hl.exec_cmd("pgrep -x hypridle >/dev/null || hypridle")'
    fi

    # On NixOS qs wraps quickshell, so /proc/<pid>/comm is "quickshell" rather than "qs"
    if [ -d "$out/share/ml4w/config/ml4w/scripts" ]; then
      find "$out/share/ml4w/config/ml4w/scripts" -type f -print0 \
        | while IFS= read -r -d "" f; do
            substituteInPlace "$f" \
              --replace-quiet "pgrep -x qs" "pgrep -x 'qs|quickshell'" \
              --replace-quiet "killall qs" "pkill -x 'qs|quickshell'"
          done
    fi

    # Rewrite shebangs first so /usr/bin/env and /bin/bash resolve into /nix/store
    patchShebangs --host "$out/share/ml4w/config"
    if [ -d "$out/share/ml4w/local" ]; then
      patchShebangs --host "$out/share/ml4w/local"
    fi

    # Strip FHS /usr/bin/ prefixes inside shell scripts without touching /nix/store paths
    find "$out/share/ml4w" -type f -name "*.sh" -print0 \
      | while IFS= read -r -d "" f; do
          substituteInPlace "$f" --replace-quiet "/usr/bin/" ""
        done

    (
      cd "$out/share/ml4w/config"
      find . \( -type f -o -type l \) | sed 's|^\./||' | LC_ALL=C sort
    ) > "$out/share/ml4w/manifest.txt"

    if [ -d "$out/share/ml4w/local" ]; then
      (
        cd "$out/share/ml4w/local"
        find . \( -type f -o -type l \) | sed 's|^\./||' | LC_ALL=C sort
      ) > "$out/share/ml4w/local-manifest.txt"
    fi

    printf '%s\n' "${source.tag}" > "$out/share/ml4w/version"

    runHook postInstall
  '';

  meta = {
    description = "ML4W Hyprland dotfiles payload (${source.tag})";
    homepage = "https://github.com/mylinuxforwork/dotfiles";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.linux;
  };
}
