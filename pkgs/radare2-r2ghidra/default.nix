# Upstream's meson build pulls ghidra-native in as a wrap subproject; the
# sandbox has no network access, so it is fetched separately and unpacked into
# subprojects/. The plugin is installed into its own prefix and a wrapper makes
# r2 pick it up through R2_LIBR_PLUGINS (loaded in addition to the built-in
# plugins).
{ lib
, stdenv
, fetchFromGitHub
, git
, meson
, ninja
, pkg-config
, python3
, zlib
, radare2
, makeWrapper
, symlinkJoin
,
}:

let
  ghidra-native = fetchFromGitHub {
    owner = "radareorg";
    repo = "ghidra-native";
    rev = "0.7.2";
    hash = "sha256-/ubxU2uWUr1brql4K9ydS4z1aH4AJyJw2y7cAPFXczE=";
  };

  r2ghidra = stdenv.mkDerivation (finalAttrs: {
    pname = "r2ghidra";
    # Must track the radare2 version passed in; the plugin builds against
    # private r_core headers.
    version = "6.2.6";

    src = fetchFromGitHub {
      owner = "radareorg";
      repo = "r2ghidra";
      tag = finalAttrs.version;
      hash = "sha256-ttdU6oHihazZb+RL2cRsWZ2T470O6ECdU7CsZQXAH8g=";
    };

    postPatch = ''
      cp -r ${ghidra-native} subprojects/ghidra-native
      chmod -R u+w subprojects/ghidra-native

      # Upstream asks the radare2 binary on PATH where plugins should go, which
      # in the sandbox resolves to the read-only radare2 store path. Make the
      # probe fail so the prefix-based fallback is used instead.
      substituteInPlace meson.build \
        --replace-fail \
          "res = run_command(['radare2','-HR2_LIBR_PLUGINS'], capture:true, check:false)" \
          "res = run_command(['false'], capture:true, check:false)"
    '';

    nativeBuildInputs = [
      git
      meson
      ninja
      pkg-config
      python3
    ];

    buildInputs = [
      radare2
      zlib
    ];

    meta = {
      description = "Ghidra decompiler plugin for radare2";
      homepage = "https://github.com/radareorg/r2ghidra";
      license = lib.licenses.lgpl3Only;
      platforms = lib.platforms.unix;
    };
  });
in
symlinkJoin {
  name = "radare2-${radare2.version}-with-r2ghidra";

  paths = [ radare2 ];

  nativeBuildInputs = [ makeWrapper ];

  postBuild = ''
    rm -f $out/bin/r2 $out/bin/radare2
    # r2ghidra ships as a core plugin and locates its sleigh language specs
    # relative to the plugin directory (via SLEIGHHOME, or r2ghidra.sleighhome).
    makeWrapper ${radare2}/bin/radare2 $out/bin/radare2 \
      --set R2_LIBR_PLUGINS ${r2ghidra}/lib/radare2/plugins \
      --set SLEIGHHOME ${r2ghidra}/lib/radare2/plugins/r2ghidra_sleigh
    ln -s radare2 $out/bin/r2
  '';

  passthru = {
    inherit r2ghidra;
  };

  meta = radare2.meta // {
    description = "radare2 with the r2ghidra decompiler plugin";
    mainProgram = "r2";
  };
}
