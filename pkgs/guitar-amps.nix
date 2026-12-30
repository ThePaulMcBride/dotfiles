{ pkgs }:
let
  inherit (pkgs) lib;
  audio = with pkgs; [
    alsa-lib
    fontconfig
    freetype
    pipewire.jack
    stdenv.cc.cc.lib
  ];
  graphics = with pkgs; [
    libGL
    libx11
    libxcb
    libxcursor
    libxext
    libxi
    libxinerama
    libxkbcommon
    libxrandr
    libxrender
    libxscrnsaver
    wayland
  ];
  binaryApp =
    {
      pname,
      version,
      title,
      url,
      hash,
      binary,
      install,
      extra ? [ ],
      sourceRoot ? null,
      icon,
      wmClass ? title,
      wrapperArgs ? [ ],
    }:
    pkgs.stdenv.mkDerivation (
      {
        inherit pname version;
        src = pkgs.fetchurl { inherit url hash; };
        nativeBuildInputs = with pkgs; [
          autoPatchelfHook
          makeWrapper
          patchelf
          unzip
        ];
        buildInputs = audio ++ graphics ++ extra;
        dontBuild = true;
        dontStrip = true;
        installPhase = ''
          runHook preInstall
          mkdir -p "$out/bin" "$out/libexec" "$out/share/applications"
          ${install}
          iconPath="$out/share/icons/hicolor/512x512/apps/${pname}.png"
          install -Dm644 "${icon}" "$iconPath"
          makeWrapper "$out/libexec/${binary}" "$out/bin/${pname}" \
            --prefix LD_LIBRARY_PATH : /run/opengl-driver/lib ${lib.escapeShellArgs wrapperArgs}
          cat > "$out/share/applications/${pname}.desktop" <<EOF
          [Desktop Entry]
          Type=Application
          Name=${title}
          Exec=$out/bin/${pname}
          Icon=$iconPath
          StartupWMClass=${wmClass}
          Terminal=false
          Categories=AudioVideo;Audio;
          EOF
          runHook postInstall
        '';
        # Upstream also loads optional libraries via dlopen (JACK, libcurl,
        # and X11/Wayland). Give both standalone and plugin ELFs the same path.
        appendRunpaths = [ (lib.makeLibraryPath (audio ++ graphics ++ extra)) ];
        meta = {
          mainProgram = pname;
          platforms = [ "x86_64-linux" ];
        };
      }
      // lib.optionalAttrs (sourceRoot != null) { inherit sourceRoot; }
    );
in
{
  soundshed-guitar = binaryApp rec {
    pname = "soundshed-guitar";
    version = "1.7.3";
    title = "Soundshed Guitar";
    url = "https://downloads.soundshed.com/downloads/1.7.3/SoundshedGuitar-1.7.3-Linux-x64.zip";
    hash = "sha256-crzzzsjM795UzAORxZhjFetCPIctr8oqFMEfbngvZNc=";
    binary = "soundshed-guitar/soundshed-guitar";
    sourceRoot = ".";
    icon = "soundshed-guitar.png";
    extra = [
      pkgs.gtk3
      pkgs.webkitgtk_4_1
    ];
    # JUCE embeds a GTK plug in an X11 window, including under XWayland.
    wrapperArgs = [
      "--set"
      "GDK_BACKEND"
      "x11"
    ];
    install = ''
      ${pkgs.imagemagick}/bin/magick opt/Soundshed/soundshed-guitar/resources/ui/images/icon.png \
        -resize 512x512 -strip ${icon}
      cp -r opt/Soundshed/soundshed-guitar "$out/libexec/"
      chmod +x "$out/libexec/soundshed-guitar/soundshed-guitar"
      cp -r usr/lib "$out/lib"
    '';
  };
  openrig = binaryApp rec {
    pname = "openrig";
    version = "0.34.0";
    title = "OpenRig";
    url = "https://github.com/Siryu6/OpenRig/releases/download/v${version}/openrig-${version}-linux-x86_64.tar.gz";
    hash = "sha256-y0ioKyUmz1TBfAFUC/K54ezEmTIzJH4ZChFQu5aLA3w=";
    binary = "pedalboard";
    wmClass = "pedalboard";
    icon = pkgs.fetchurl {
      url = "https://raw.githubusercontent.com/Siryu6/OpenRig/v${version}/brand/png/icon-dark-512.png";
      hash = "sha256-sPmKVPPLu5CQ3iM6/tLUa0hSlGeQ8v9bO1KXh2TrsbY=";
    };
    # Request a JACK buffer for OpenRig without forcing the system clock.
    wrapperArgs = [
      "--set-default"
      "PIPEWIRE_LATENCY"
      "256/48000"
    ];
    extra = [
      pkgs.lilv
      pkgs.serd
    ];
    install = ''
      install -m755 pedalboard "$out/libexec/pedalboard"
      install -Dm644 LICENSE "$out/share/licenses/openrig/LICENSE"
    '';
  };
  tone3000 = binaryApp rec {
    pname = "tone3000";
    version = "0.0.14";
    title = "TONE3000";
    url = "https://github.com/tone-3000/tone3000-plugin/releases/download/v${version}/TONE3000-v${version}-linux-x64.tar.gz";
    hash = "sha256-pJjGmfWtSVdMnt02VPkVQ9NzXN7kD/sFsgGwCrsK364=";
    binary = "TONE3000";
    extra = [ (lib.getLib pkgs.curl) ];
    icon = "tone3000.png";
    wrapperArgs = [
      "--set-default"
      "PIPEWIRE_LATENCY"
      "256/48000"
    ];
    install = ''
      install -m755 TONE3000 "$out/libexec/TONE3000"
      for format in vst3 lv2 clap; do
        mkdir -p "$out/lib/$format"
        cp -r TONE3000.$format "$out/lib/$format/"
      done
      mkdir -p "$out/share/tone3000"
      cp -r factory-presets "$out/share/tone3000/"
    '';
  };
}
