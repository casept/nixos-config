{ lib, nix-update-script, buildNpmPackage, fetchFromCodeberg, nodejs_22, kdePackages, zip }:
buildNpmPackage (finalAttrs: {
  pname = "krohnkite";
  version = "0.9.11.1-unstable-2026-12-04";

  src = fetchFromCodeberg {
    owner = "anametologin";
    repo = "Krohnkite";
    rev = "4d8711639571ca001008c262bea6e982c8076877";
    hash = "sha256-YlVdRyP0jqIn8xG/+YdzTE7I7C78NzfiCXqfRb9QtEc=";
  };

  npmDepsHash = "sha256-KurScPcdLUcNe/czL9QIxjPLmkeyHUDckHrMGDVFH1s=";

  dontWrapQtApps = true;

  nodejs = nodejs_22;

  nativeBuildInputs = [
    kdePackages.kpackage
    zip
    kdePackages.kwin
  ];

  npmBuildScript = "tsc";

  installPhase = ''
    runHook preInstall

    substituteInPlace Makefile --replace-fail '7z a -tzip' 'zip -r'
    # Override PROJECT_VER and PROJECT_REV because we don't have .git
    make \
      KWINPKG_FILE=krohnkite.kwinscript \
      PROJECT_REV=4d87116 \
      PROJECT_VER=${finalAttrs.version} \
      krohnkite.kwinscript
    kpackagetool6 --type=KWin/Script --install=krohnkite.kwinscript --packageroot=$out/share/kwin/scripts

    runHook postInstall
  '';

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Dynamic Tiling Extension for KWin 6";
    homepage = "https://codeberg.org/anametologin/Krohnkite";
    license = lib.licenses.mit;
    platforms = lib.platforms.all;
  };
})
