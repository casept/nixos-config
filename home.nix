{ config, pkgs, ... }: {
  programs.home-manager.enable = true;

  programs.git = {
    enable = true;
    maintenance = {
      enable = true;
      repositories = [ "${config.home.homeDirectory}/dotfiles" ];
    };
  };

  home.username = "casept";
  home.homeDirectory = "/home/casept";

  home.stateVersion = "24.05";

  xdg.mime.enable = true;
  xdg.mimeApps.enable = true;
  xdg.mimeApps.defaultApplications = {
    "text/html" = "org.mozilla.firefox.desktop";
    "x-scheme-handler/http" = "org.mozilla.firefox.desktop";
    "x-scheme-handler/https" = "org.mozilla.firefox.desktop";
    "x-scheme-handler/about" = "org.mozilla.firefox.desktop";
    "x-scheme-handler/unknown" = "org.mozilla.firefox.desktop";
    # Registered by claude-code; managed here so it survives HM activation.
    "x-scheme-handler/claude-cli" = "claude-code-url-handler.desktop";

    "application/x-bittorrent" = "com.transmissionbt.Transmission.desktop";
    "x-scheme-handler/magnet" = "com.transmissionbt.Transmission.desktop";

    "application/vnd.apple.mpegurl" = "vlc.desktop";
    "application/x-mpegurl" = "vlc.desktop";
    "video/3gpp" = "org.videolan.VLC.desktop";
    "video/mp4" = "org.videolan.VLC.desktop";
    "video/mpeg" = "org.videolan.VLC.desktop";
    "video/ogg" = "org.videolan.VLC.desktop";
    "video/quicktime" = "org.videolan.VLC.desktop";
    "video/webm" = "org.videolan.VLC.desktop";
    "video/x-m4v" = "org.videolan.VLC.desktop";
    "video/ms-asf" = "org.videolan.VLC.desktop";
    "video/x-ms-wmv" = "org.videolan.VLC.desktop";
    "video/x-msvideo" = "org.videolan.VLC.desktop";
  };

  programs.vscode = {
    enable = true;
    package = pkgs.unstable.vscode.fhs;
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
    # Handled by dotfiles
    enableZshIntegration = false;
    enableBashIntegration = false;
    config.global = {
      load_dotenv = true;
      strict_env = true;
    };
  };

  # Enable native Wayland support
  home.sessionVariables.NIXOS_OZONE_WL = "1";

  home.packages = with pkgs; [
    # Editors
    unstable.helix
    unstable.zed-editor
    (pkgs.writeShellScriptBin "z" "exec -a $0 ${unstable.zed-editor}/bin/zeditor $@")

    # Linters and formatters (global for convenience)
    shellcheck
    nixpkgs-fmt
    unstable.nixd
    # Misc. tools
    atuin
    cloudflared
    starship
    ripgrep
    ripgrep-all
    fzf
    gnupg
    htop
    stow
    tmux
    wget
    curl
    unar
    unzip
    binutils
    file
    killall
    xkill
    git
    git-lfs
    sshfs
    pv
    monitorets
    imv
    unstable.glab
    unstable.github-cli
    unstable.gitlab-ci-local

    (unstable.callPackage ./pkgs/ghidra-wrapped { })
    (unstable.callPackage ./pkgs/radare2-r2ghidra { radare2 = unstable.radare2; })
    unstable.binwalk

    # Nix-specific tools
    (appimage-run.override { extraPkgs = pkgs: [ pkgs.libxshmfence ]; })
    nix-index
    patchelf
    cachix
    nix-tree

    # Games
    prismlauncher
    wineWow64Packages.full
    steam-run

    # Note-taking
    simple-scan

    # Diagnostics
    nmap
    inetutils
    ethtool
    usbutils

    # Media
    unstable.droidcam
    unstable.obs-studio
    unstable.obs-studio-plugins.wlrobs

    # Vibes
    unstable.claude-code
    opencode

    # Misc
    bubblewrap
    tio
    wl-clipboard
  ];
}
