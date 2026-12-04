{ stdenv, lib, fetchFromGitHub }:
stdenv.mkDerivation {
  pname = "renesas-usb-fw";
  version = "2019-07-08";

  src = fetchFromGitHub {
    owner = "open-astro";
    repo = "uPD72020x";
    rev = "1f70386dd101faffcac51e5e2c15100246f50946";
    hash = "sha256-j1kiS88fUuRoyVOjybF1TPK76DrBSW5gflE/Tofwcgo=";
  };

  installPhase = ''
    runHook preInstall
    install -Dm644 UPDATE.mem $out/lib/firmware/renesas_usb_fw.mem
    install -Dm644 LICENSE.md $out/share/licenses/renesas-usb-fw/LICENSE.md
    runHook postInstall
  '';

  meta = with lib; {
    description = "Renesas uPD720201/uPD720202 xHCI firmware";
    homepage = "https://github.com/open-astro/uPD72020x";
    # Vendor EULA: no redistribution (clause 2.5).
    license = licenses.unfree;
    platforms = platforms.linux;
  };
}
