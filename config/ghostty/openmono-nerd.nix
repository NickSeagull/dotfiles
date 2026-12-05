{ lib, stdenvNoCC, fetchurl, unzip }:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "openmono-nerd";
  version = "1.001";
  src = fetchurl {
    url = "https://github.com/anomalyco/openmono/releases/download/v${finalAttrs.version}/OpenMonoNerd-${finalAttrs.version}.zip";
    hash = "sha256-HOQfwJ7BgCROzBwV0B2it1X+SRKMR5ZLiiPnYx3A5mc=";
  };
  nativeBuildInputs = [ unzip ];
  dontBuild = true;
  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/share/fonts/truetype" ttf/*.ttf
    notices="$out/share/doc/${finalAttrs.pname}"
    install -Dm644 -t "$notices" OFL.txt NERD-FONTS.md
    cp -R licenses "$notices/"
    runHook postInstall
  '';
  meta = {
    description = "OpenMono with Nerd Font glyphs";
    homepage = "https://github.com/anomalyco/openmono";
    license = lib.licenses.ofl;
    platforms = lib.platforms.all;
  };
})
