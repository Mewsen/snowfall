{
  lib,
  stdenvNoCC,
  fetchFromGitHub,
  gettext,
}:
stdenvNoCC.mkDerivation {
  pname = "budslink-companion";
  version = "0.2.2-unstable-2026-12-20";

  src = fetchFromGitHub {
    owner = "maniacx";
    repo = "BudsLink-Companion";
    rev = "682a1507a1c898caced892adfa600188df93d0ea";
    hash = "sha256-irKmN+hwK/7UP1i5hUVpE/AP3zerXd4dy6CNUfz+pdk=";
  };

  nativeBuildInputs = [ gettext ];

  installPhase = ''
    runHook preInstall
    id=com.github.maniacx.BudsLink-Companion
    package="$out/share/plasma/plasmoids/$id"
    mkdir -p "$package"
    cp -r contents metadata.json "$package"
    for po in translate/*.po; do
      messages="$package/contents/locale/$(basename "$po" .po)/LC_MESSAGES"
      mkdir -p "$messages"
      msgfmt "$po" -o "$messages/plasma_applet_$id.mo"
    done
    runHook postInstall
  '';

  meta = {
    description = "Plasma widget for BudsLink";
    homepage = "https://github.com/maniacx/BudsLink-Companion/tree/Plasma-Widget";
    license = lib.licenses.gpl3Plus;
    platforms = lib.platforms.linux;
  };
}
