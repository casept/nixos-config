# FlexBV Free (PCB/boardview viewer) is shipped as a prebuilt ELF that only
# links against zlib and glibc; SDL3 is statically linked and GTK3 is used for
# the native dialogs, both reaching their backends through dlopen at runtime.
# The binary carries `.note.dlopen` metadata for the SDL backends, so
# autoPatchelfHook puts those on the RUNPATH, while wrapGAppsHook3 provides
# the GTK schemas and module paths.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  wrapGAppsHook3,
  gtk3,
  gsettings-desktop-schemas,
  zlib,
  wayland,
  libxkbcommon,
  libdecor,
  libglvnd,
  libx11,
  libxext,
  libxcursor,
  libxrandr,
  libxi,
  libxfixes,
  libxrender,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flexbv-free";
  version = "6.0507";

  src = fetchurl {
    url = "https://pldaniels.com/flexbv6/releases/flexbv-free-${finalAttrs.version}-linux-x86_64.tar.gz";
    hash = "sha256-3BEQ7yCTJbwKpDVFTcNb0TxgR2mg5Dv2HlYCa9FOvho=";
  };

  sourceRoot = "${finalAttrs.pname}-${finalAttrs.version}-linux-x86_64";

  nativeBuildInputs = [
    autoPatchelfHook
    wrapGAppsHook3
  ];

  buildInputs = [
    gsettings-desktop-schemas
    zlib
    stdenv.cc.cc.lib
    wayland
    libxkbcommon
    libdecor
    libglvnd
    libx11
    libxext
    libxcursor
    libxrandr
    libxi
    libxfixes
    libxrender
  ];

  # GTK3 is used for the native file dialogs but is not part of the binary's
  # `.note.dlopen` metadata, so it has to be added to the RUNPATH explicitly.
  runtimeDependencies = [
    gtk3
  ];

  # Steamworks integration and legacy PowerVR GLES are optional and are not
  # present on a normal Linux desktop, so their absence is not fatal.
  autoPatchelfIgnoreMissingDeps = [
    "libsteam_api.so"
    "libGLES_CM.so.1"
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall

    install -Dm755 flexbv $out/bin/flexbv
    cp -r share $out/share
    install -Dm644 LICENCE.txt $out/share/licenses/${finalAttrs.pname}/LICENCE.txt

    runHook postInstall
  '';

  meta = {
    description = "Viewer for PCB/laptop/motherboard boardview layouts (free edition)";
    homepage = "https://pldaniels.com/flexbv6";
    license = lib.licenses.unfree;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    maintainers = [ ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "flexbv";
  };
})
