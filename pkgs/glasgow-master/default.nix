{ lib
, python3Packages
, fetchFromGitHub
, fetchPypi
, cmake
, glasgow
}:

let
  pyccobs = python3Packages.buildPythonPackage {
    pname = "pyccobs";
    version = "0.1.4";
    pyproject = true;

    src = fetchPypi {
      pname = "pyccobs";
      version = "0.1.4";
      hash = "sha256-7AkBLFknsGlbk822hclMQKGcdKr59jRNoSu776PPLnU=";
    };

    nativeBuildInputs = [ cmake ];
    build-system = [ python3Packages.setuptools ];
    dontUseCmakeConfigure = true;

    meta = {
      description = "Portable ctypes bindings for ccobs";
      homepage = "https://github.com/Elizafox/pyccobs";
      license = lib.licenses.bsd0;
    };
  };

  rev = "aa2881541eb9c0172e956a607dc7831fcc293cb2";
  shortRev = builtins.substring 0 7 rev;
  version = "0-unstable-2026-12-11";
  pdmVersion = "0.1.dev0+g${shortRev}";

  glasgowDeps = [ pyccobs ] ++ (with python3Packages; [
    fx2
    aiohttp
    amaranth
    colorama
    enum-tools
    importlib-resources
    libusb1
    packaging
    platformdirs
    pyvcd
    typing-extensions
    tqdm
  ]);
in
glasgow.overrideAttrs (old: {
  pname = "glasgow-master";
  inherit version;

  src = fetchFromGitHub {
    owner = "GlasgowEmbedded";
    repo = "glasgow";
    inherit rev;
    hash = "sha256-ue6tp9HIUD2WSq7L+Yw57TazryV40b0WokAvHExeQ6s=";
  };

  # The original preBuild compiles FX2 firmware to verify it matches the
  # checked-in blob byte-for-byte. This requires the exact same sdcc version
  # upstream used (4.6.0) and is not essential – the checked-in blob is
  # what gets loaded at runtime. Skip the firmware build to avoid sdcc
  # version sensitivity; just set the SCM version for the Python build.
  preBuild = ''
    cd software
    export PDM_BUILD_SCM_VERSION="${pdmVersion}"
  '';

  dependencies = glasgowDeps;

  # Also need them in propagatedBuildInputs so the build-time environment
  # (and pythonRuntimeDepsCheckHook) can find them.
  propagatedBuildInputs = glasgowDeps;

  # pyvcd<0.5 not satisfied by nixpkgs 0.5.x
  pythonRelaxDeps = [ "pyvcd" ];

  passthru = (old.passthru or { }) // {
    updateScript = null;
  };

  meta = old.meta // {
    version = version;
  };
})
