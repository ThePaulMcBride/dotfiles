{ stdenvNoCC, fetchurl }:
let
  pname = "eden-emulator";
  version = "nightly-2026-12-19-8aeb5cdd3d";

  appImageUrl =
    "https://nightly.eden-emu.dev/v1797714445.8aeb5cdd3d/Eden-Linux-8aeb5cdd3d-amd64-clang-pgo.AppImage";
  appImageHash = "sha256-SwHqSOa7NqK/q9kPZCKvIK7C9usSSjhboCigoQ/Iv5k=";

  iconUrl = "https://eden-emu.dev/assets/logos/logo.png";
  iconHash = "sha256-Z+QpF1AX5UZKqPuBM4U1nzAbrAhr1IBhy4RApW/kLOc=";
in
stdenvNoCC.mkDerivation {
  inherit pname version;

  src = fetchurl {
    url = appImageUrl;
    hash = appImageHash;
  };

  iconSrc = fetchurl {
    url = iconUrl;
    hash = iconHash;
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 "$src" "$out/bin/eden-emulator"
    ln -s eden-emulator "$out/bin/eden"

    install -Dm644 "$iconSrc" \
      "$out/share/icons/hicolor/192x192/apps/dev.eden_emu.eden.png"

    install -Dm644 /dev/stdin "$out/share/applications/dev.eden_emu.eden.desktop" <<'EOF'
    [Desktop Entry]
    Type=Application
    Version=1.0
    Name=Eden Emulator
    Comment=Nintendo Switch emulator
    Exec=eden-emulator
    TryExec=eden-emulator
    Icon=dev.eden_emu.eden
    Categories=Game;Emulator;
    Terminal=false
    EOF

    runHook postInstall
  '';
}
