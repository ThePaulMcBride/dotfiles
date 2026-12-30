{
  quiver-launcher,
  fetchurl,
  runCommand,
  dwarfs,
  makeWrapper,
}:
let
  version = "4.3.0";
  src = fetchurl {
    url = "https://github.com/QuiverLauncher/quiver-launcher/releases/download/v${version}/QuiverLauncher_${version}_amd64.AppImage";
    hash = "sha256-GV9XKHSdS66PA73I+LDSNKUrcMT9ev5MsJA/poGegYg=";
  };
in
# Keep nixpkgs' Steam runtime, but use the upstream binary instead of compiling Rust.
quiver-launcher.override {
  quiver-launcher-unwrapped =
    runCommand "quiver-launcher-bin-${version}"
      {
        inherit version;
        meta.mainProgram = "quiver-launcher";
        nativeBuildInputs = [
          dwarfs
          makeWrapper
        ];
      }
      ''
        mkdir -p "$out/app"
        dwarfsextract -i ${src} -o "$out/app"
        makeWrapper "$out/app/AppRun" "$out/bin/quiver-launcher" --set APPDIR "$out/app"
        install -Dm644 "$out/app/Quiver Launcher.png" "$out/share/icons/hicolor/256x256/apps/quiver-launcher.png"
        install -Dm644 "$out/app/Quiver Launcher.desktop" "$out/share/applications/com.quiverlauncher.QuiverLauncher.desktop"
        substituteInPlace "$out/share/applications/com.quiverlauncher.QuiverLauncher.desktop" \
          --replace-fail 'Exec=quiver-launcher' 'Exec=quiver-launcher %u' \
          --replace-fail 'Categories=' 'Categories=Game;'
      '';
}
