{ pkgs, lib, ... }:

{

  hardware.enableRedistributableFirmware = lib.mkDefault true;
  hardware.firmware = [ (pkgs.callPackage ../pkgs/renesas-usb-fw { }) ];

  boot.initrd.availableKernelModules =
    [ "xhci_pci" "ehci_pci" "ahci" "sd_mod" "sdhci_pci" ];
  boot.kernelModules = [ "kvm-amd" ];
  boot.extraModulePackages = [ ];

  nix.settings.max-jobs = lib.mkDefault 12;

  # Firmware updates
  services.fwupd.enable = true;

  #### Input configuration ####
  # Enable touchpad support.
  services.libinput.enable = true;

  # Fingerprint scanner
  services.fprintd.enable = true;
  security.pam.services.login.fprintAuth = true;

  # Bluetooth
  hardware.bluetooth.enable = true;

  # Audio
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
}
