{ pkgs
, lib
, nixpkgs
, nixpkgs-unstable
, nixos-hardware
, home-manager
, comma
, ...
}: {

  imports = [ ../workstation ../builders.nix ../hardware/t14.nix ];

  # I like systemd, fite me
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 5;
  boot.loader.systemd-boot.editor = false;

  networking.hostName = "laptop";
  networking.hostId = "dee1e291";

  # So I can keep using old podman containers
  users.users.casept.subUidRanges = lib.mkForce [{ startUid = 524288; count = 65536; }];
  users.users.casept.subGidRanges = lib.mkForce [{ startGid = 524288; count = 65536; }];

  # See https://grahamc.com/blog/erase-your-darlings for rationale behind this setup

  # / is wiped on every boot to keep unmanaged state under control
  fileSystems."/" = {
    device = "zroot/expendable/wipedonboot";
    fsType = "zfs";
  };
  boot.initrd.systemd.services.rollback-root = {
    description = "Roll back the root dataset";
    wantedBy = [ "initrd.target" ];
    after = [ "zfs-import.target" ];
    before = [ "sysroot.mount" ];
    unitConfig.DefaultDependencies = "no";
    serviceConfig.Type = "oneshot";
    script = "zfs rollback -r zroot/expendable/wipedonboot@blank";
  };

  fileSystems."/nix" = {
    device = "zroot/expendable/nix";
    fsType = "zfs";
    neededForBoot = true;
  };

  # This is where precious system state outside /home is stored
  fileSystems."/persist" = {
    device = "zroot/precious/systempersist";
    fsType = "zfs";
    neededForBoot = true;
  };

  fileSystems."/home" = {
    device = "zroot/precious/home";
    fsType = "zfs";
    neededForBoot = true;
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/BE8C-C84E";
    fsType = "vfat";
    neededForBoot = true;
    options = [ "fmask=0077" "dmask=0077" "defaults" ];
  };

  environment.persistence."/persist" = {
    hideMounts = true;
    directories = [
      "/etc/NetworkManager/system-connections"
      "/etc/nixos"
      # Bluetooth pairings
      "/var/lib/bluetooth"
      # upower histograms for battery life prediction
      "/var/lib/upower"
      # UID/GID allocations, so file ownership stays stable across boots
      "/var/lib/nixos"
      { directory = "/root"; mode = "0700"; }
      "/var/log"
      "/var/lib/systemd/timers"
      { directory = "/var/lib/containers"; mode = "0700"; }
      "/var/lib/libvirt"
      "/var/lib/flatpak"
    ];
    files = [
      "/etc/machine-id"
      "/var/lib/systemd/credential.secret"
    ];
  };

  # Remember user credentials.
  # Not handled by impermanence: NixOS' user activation replaces /etc/shadow via
  # rename(), which fails on a bind-mounted file.
  environment.etc."shadow" = { source = "/persist/etc/shadow"; };
  environment.etc."shadow-" = { source = "/persist/etc/shadow-"; };

  # Remember SSH host keys
  services.openssh = {
    hostKeys = [
      {
        path = "/persist/etc/ssh/ssh_host_ed25519_key";
        type = "ed25519";
      }
      {
        path = "/persist/etc/ssh/ssh_host_rsa_key";
        type = "rsa";
        bits = 4096;
      }
    ];
  };

  # Needed so that nixos-hardware enables CPU microcode updates
  hardware.enableRedistributableFirmware = true;

  boot.zfs.forceImportRoot = false;
  boot.zfs.requestEncryptionCredentials = true;
  # ZFS services
  services.zfs.autoSnapshot.enable = true;
  # ZFS scrubbing, but only on AC power
  services.zfs.autoScrub.enable = true;
  systemd.services.zfs-scrub.unitConfig.ConditionACPower = true;
  # ZFS trim, but also only on AC
  services.zfs.trim.enable = true;
  systemd.services.zpool-trim.unitConfig.ConditionACPower = true;

  boot.kernelPackages = pkgs.callPackage ../pkgs/linux-hardened { };
}
