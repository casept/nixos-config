# Ghidra wrapped so that the `ghidra` command launches via PyGhidra, giving
# Python 3 scripting support (the default launcher only ships Jython/Python 2,
# which newer Ghidra releases no longer provide).
#
# We bypass Ghidra's pyghidraRun launcher because it insists on
# creating/managing its own venv under ~/.config/ghidra (the Nix python is
# "externally managed"), which ignores the pyghidra we provide. Instead we
# invoke `python -m pyghidra` directly with a pyghidra-enabled interpreter and
# a JDK, exactly as the launcher would after its venv dance.
{ python3, ghidra, openjdk25, symlinkJoin, makeWrapper }:
let
  pyghidraEnv = python3.withPackages (ps: [ ps.pyghidra ]);
in
symlinkJoin {
  name = "ghidra-pyghidra";
  paths = [ ghidra ];
  nativeBuildInputs = [ makeWrapper ];
  postBuild = ''
    rm -f $out/bin/ghidra
    makeWrapper ${pyghidraEnv}/bin/python3 $out/bin/ghidra \
      --add-flags "-m pyghidra -g --install-dir ${ghidra}/lib/ghidra" \
      --set JAVA_TOOL_OPTIONS "-Dghidra.disable.loopback.server.authentication=true" \
      --set JAVA_HOME ${openjdk25} \
      --prefix PATH : ${openjdk25}/bin \
      --set GHIDRA_INSTALL_DIR ${ghidra}/lib/ghidra
  '';
}
