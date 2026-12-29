{
  lib,
  stdenvNoCC,
  fetchurl,
  bashInteractive,
  coreutils,
  findutils,
  gnugrep,
  iw,
}:
stdenvNoCC.mkDerivation {
  pname = "holo-realtek-firmware-toggles";
  version = "1.4";

  src = fetchurl {
    url = "https://raw.githubusercontent.com/evlaV/holo/a49f24b1f9900f53300e1ae690f8a2e2728b3c84/holo-realtek-firmware-toggles/holo-realtek-firmware-toggles";
    sha256 = "0534273eb532593bfe977835666f88a9f50f5f2edd8d6792f55202f65ba757f8";
  };

  dontUnpack = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/holo-realtek-firmware-toggles"
    substituteInPlace "$out/bin/holo-realtek-firmware-toggles" \
      --replace-fail '#!/bin/bash' '#!${lib.getExe bashInteractive}
    export PATH="${
      lib.makeBinPath [
        coreutils
        findutils
        gnugrep
        iw
      ]
    }:$PATH"'
    runHook postInstall
  '';

  meta = {
    description = "Low-latency controls for the Steam Frame wireless adapter";
    homepage = "https://github.com/evlaV/holo";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
    mainProgram = "holo-realtek-firmware-toggles";
  };
}
