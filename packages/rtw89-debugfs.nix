{
  lib,
  stdenv,
  kernel,
}:
stdenv.mkDerivation {
  pname = "rtw89-debugfs";
  inherit (kernel) version src;

  nativeBuildInputs = kernel.moduleBuildDependencies;
  hardeningDisable = [ "pic" ];

  unpackPhase = ''
    runHook preUnpack
    tar -xf "$src" --strip-components=1 --wildcards '*/drivers/net/wireless/realtek/rtw89'
    runHook postUnpack
  '';

  buildPhase = ''
    runHook preBuild
    make -C ${kernel.dev}/lib/modules/${kernel.modDirVersion}/build \
      M="$PWD/drivers/net/wireless/realtek/rtw89" -j"$NIX_BUILD_CORES" \
      CONFIG_RTW89_DEBUG=y CONFIG_RTW89_DEBUGMSG=y CONFIG_RTW89_DEBUGFS=y \
      KCFLAGS="-DCONFIG_RTW89_DEBUG=1 -DCONFIG_RTW89_DEBUGMSG=1 -DCONFIG_RTW89_DEBUGFS=1" \
      modules
    runHook postBuild
  '';

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/lib/modules/${kernel.modDirVersion}/updates/rtw89" \
      drivers/net/wireless/realtek/rtw89/*.ko
    runHook postInstall
  '';

  meta = {
    description = "rtw89 Wi-Fi drivers with their debugfs interface enabled";
    license = lib.licenses.gpl2Only;
    platforms = lib.platforms.linux;
  };
}
