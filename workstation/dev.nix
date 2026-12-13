{ pkgs, ... }:

let
  glasgow-master = pkgs.callPackage ../pkgs/glasgow-master {
    glasgow = pkgs.glasgow;
  };
in
{
  services.udev.packages = [ glasgow-master ];

  # DJI and FTDI devices
  services.udev.extraRules = ''
    ATTRS{idVendor}=="2ca3", MODE="0660", GROUP="wheel"
    ATTRS{idVendor}=="0403", MODE="0660", GROUP="wheel"
    # Pico Technology scopes/loggers (PicoScope, PicoLog, TC-08, DrDAQ, ...)
    ATTRS{idVendor}=="0ce9", MODE="0660", GROUP="wheel"
  '';

  environment.systemPackages = with pkgs; [
    # Common programming tools I always want available
    # C/C++
    unstable.gcc
    unstable.clang
    unstable.clang-tools
    unstable.ccacheWrapper
    unstable.ccache
    # Go
    unstable.go
    unstable.gopls
    unstable.delve
    unstable.gotests
    unstable.impl
    # Python
    python3

    android-tools
    glasgow-master
    (pkgs.callPackage ../pkgs/flexbv-free { })
  ];
}
