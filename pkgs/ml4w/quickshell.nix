{
  symlinkJoin,
  makeWrapper,
  quickshell,
  kdePackages,
}:

let
  qmlPath = "${kdePackages.qt5compat}/lib/qt-6/qml:${kdePackages.qtdeclarative}/lib/qt-6/qml";
in
symlinkJoin {
  name = "ml4w-quickshell-${quickshell.version}";
  paths = [ quickshell ];
  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    for bin in quickshell qs; do
      if [ -e "$out/bin/$bin" ]; then
        wrapProgram "$out/bin/$bin" \
          --prefix QML2_IMPORT_PATH : "${qmlPath}"
      fi
    done
  '';

  inherit (quickshell) meta;
}
