{ stdenv, fetchurl, lv2 }:
let
  rev = "5d52a0c6e8863c058c2aab2dea9f901a90d96eb9";
in
stdenv.mkDerivation {
  pname = "openrig-caps";
  version = "0.9.26";
  src = fetchurl {
    name = "caps-lv2-${rev}.tar.gz";
    url = "https://codeload.github.com/moddevices/caps-lv2/tar.gz/${rev}";
    hash = "sha256-xX+KzrGovzhFFskCIkoOZfNHMGhZOcDAy1waXg44iJY=";
  };
  buildInputs = [ lv2 ];
  # Build only the two CAPS effects used by the rig.
  installPhase = ''
    runHook preInstall
    for effect in Noisegate Plate; do
      make -C "plugins/mod-caps-$effect.lv2" install PREFIX="$out"
    done
    runHook postInstall
  '';
  dontBuild = true;
}
