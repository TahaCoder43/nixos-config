# Edit this configuration file to define what should be installed on your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  config,
  pkgs,
  lib,
  inputs,
  pkgs-unstable,
  nixpkgs26,
  updated-unstable,
  ...
}:

let
  unstable =
    import
      (fetchTarball {
        name = "nixos-unstable";
        url = "https://github.com/NixOS/nixpkgs/archive/0aa475546ed21629c4f5bbf90e38c846a99ec9e9.tar.gz";
        sha256 = "0vqzingl03yz185112lw0hf8idggkwxc6bjswgvyhjc6yx0pvhnz";
      })
      {
        config.allowUnfree = true;
        system = "x86_64-linux";
      };
in
{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    (import ./modules/keyboard-and-fonts.nix { inherit pkgs unstable; })
    ./modules/hyprland.nix
    (import ./modules/waydroid.nix { inherit pkgs lib; })
    ./modules/networking.nix
    ./modules/obsidian.nix
    ./modules/tmux.nix
    ./modules/rofi.nix
    ./modules/firewall.nix
    ./modules/flatpak.nix
    ./modules/n8n.nix
    ./modules/flameshot.nix
    ./modules/keyd.nix
    ./modules/alarms.nix
    ./modules/sudo-rules.nix
    ./modules/voxd.nix
    ./modules/docker.nix
    # ./modules/udev.nix
    # ./modules/postfix.nix
    # ./modules/cage-xtmapper.nix
    # ./modules/mdn-cli.nix
    # ./modules/swhkd.nix
    ./modules/android-dev.nix
  ];

  # Bootloader.
  # boot.loader.systemd-boot.enable = true;
  boot.loader = {
    # efi = { canTouchEfiVariables = true; };
    grub = {
      enable = true;
      efiSupport = true;
      device = "nodev"; # did not set it to /dev/sda because I could use this configuration on /dev/sdb (maybe it works like this)
      efiInstallAsRemovable = true; # So grub can remove /boot/EFI/BOOT/BOOTX64.EFI, reference: https://discourse.nixos.org/t/change-bootloader-to-grub/49947/2
    };
  };

  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  hardware.opengl = {
    enable = true;
    # driSupport = true;
    driSupport32Bit = true;
    extraPackages = with pkgs; [
      vulkan-loader
      vulkan-validation-layers
      vulkan-extension-layer
    ];
  };

  hardware.bluetooth.enable = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # nix.extraOptions = ''
  #   access-tokens = github.com=${builtins.readFile "./.github_access"}
  # '';

  # Set your time zone.
  time.timeZone = "Asia/Karachi";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ur_PK";
    LC_IDENTIFICATION = "ur_PK";
    LC_MEASUREMENT = "ur_PK";
    LC_MONETARY = "ur_PK";
    LC_NAME = "ur_PK";
    LC_NUMERIC = "ur_PK";
    LC_PAPER = "ur_PK";
    LC_TELEPHONE = "ur_PK";
    LC_TIME = "ur_PK";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.taham = {
    isNormalUser = true;
    description = "Taha ibn Munawar";
    extraGroups = [
      "wheel"
      "ydotool"
      "uinput"
      "input"
      "kvm"
      "plugdev"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      go-2fa
    ];
  };

  users.groups = {
    ydotool.members = [ "taham" ];
    uinput.members = [ "taham" ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;
  nixpkgs.config.rocmSupport = true;

  environment.sessionVariables = {
    YDOTOOL_SOCKET = "/home/taham/.ydotool_socket";
    GDK_BACKEND = "wayland,x11,*";
    QT_QPA_PLATFORM = "wayland";
    QT_QPA_PLATFORMTHEME = "qt6ct";
    SDL_VIDEODRIVER = "wayland";
    CLUTTER_BACKEND = "wayland";
    XDG_SESSION_TYPE = "wayland";
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_DESKTOP = "Hyprland";
    ZDOTDIR = "/home/taham/.config/zsh";
  };

  environment.systemPackages = with pkgs; [

    # compilors, interpreters, linters, lsps, formatters
    astro-language-server
    cargo
    gcc
    gnumake
    gradle
    lldb
    nil
    nixfmt-rfc-style
    nodejs_24
    pyright # python lsp
    python312
    ruff # python linter
    rustc
    rustfmt
    rust-analyzer
    sqlite
    svelte-language-server
    temurin-bin
    typescript-language-server
    vscode-langservers-extracted

    # TUIs, CLIs
    btop
    bvi
    gitui
    neovim
    oh-my-posh
    vim
    bluez
    yazi

    # Terminals, shells, multiplexers
    antigen
    foot
    kitty
    zsh

    # Dev tools
    apktool
    appimage-run
    ffmpeg_6-full
    fzf
    git
    jq
    mailutils
    nmap
    pkgs-unstable.ollama
    # pkgs-unstable.python313Packages.paddleocr
    ripgrep # grep alternative
    tree
    (import ./derivations/tunnelmole.nix { pkgs = pkgs; })
    wget
    # remember to add zoxide

    # Utility tools and important libraries
    aria2
    at
    dig
    evtest
    exiftool
    file
    gammastep
    # inputs.llm-agents.packages.${pkgs.system}.voxtype
    inputs.nix-autobahn.packages."${pkgs.system}".nix-autobahn
    iotop
    libinput # to debug input events
    lshw
    libmtp
    libnotify
    usbutils
    mullvad-vpn
    nethogs
    ntfs3g # Required to be able to work with ntfs file system
    openvpn
    p7zip
    pciutils # provides lspci command to show usb device information
    rnote
    smartmontools # hard disk smart test runner
    steam-run
    unrar
    wev # debug input events for wayland
    wireguard-tools
    wl-clipboard
    wlr-randr
    xournalpp
    ydotool
    updated-unstable.yt-dlp
    zenity

    # GUIs, icon packs, layouts
    # (android-studio.overrideAttrs (
    #   oldAttrs:
    #   makeDesktopItem (
    #     oldAttrs.desktopItem
    #     // {
    #       exec = "QT_QPA_PLATFORM=wayland ${oldAttrs.pname}";
    #     }
    #   )
    # ))
    android-studio
    awatcher
    eyedropper
    fragments
    gimp
    gnome-clocks
    kdePackages.dolphin
    kdePackages.gwenview
    kdePackages.qtsvg
    kdePackages.filelight
    # kdePackages.kdenlive
    localsend
    microsoft-edge
    obs-studio
    motrix
    # unstable.activitywatch # for some reason stable version failed to build, meanwhile unstable succeded ????
    (pkgs-unstable.python3.withPackages (
      ps: with ps; [
        jupyterlab
        jupyterlab-vim
      ]
    ))
    sqlitebrowser
    swaynotificationcenter
    slurp
    qbittorrent
    unstable.inkscape
    vlc
    webfontkitgenerator
    wf-recorder
    wl-color-picker

    # Libraries, dependencies, drivers
    kdePackages.qt6ct
    libsForQt5.qt5.qtwayland
    mesa
    inputs.translate-onscreen-arabic.packages."${pkgs.system}".default
    # (unstable.libsForQt5.qtstyleplugin-kvantum.override { qtbase = kdePackages.qtbase; })
    # intel-ocl # Opencl runtime for intel

  ];

  services.flatpak.enable = true;
  services.input-remapper.enable = true;
  services.mullvad-vpn.enable = true;

  # got from https://unix.stackexchange.com/questions/379632/how-to-set-the-default-browser-in-nixos
  xdg.mime.defaultApplications = {
    "text/html" = "microsoft-edge.desktop";
    "video/mp4" = "vlc.desktop";
    "video/x-matroska" = "vlc.desktop"; # .mkv
    "video/webm" = "vlc.desktop";
    "video/x-msvideo" = "vlc.desktop"; # .avi
    "x-scheme-handler/http" = "microsoft-edge.desktop";
    "x-scheme-handler/https" = "microsoft-edge.desktop";
    "x-scheme-handler/about" = "microsoft-edge.desktop";
    "x-scheme-handler/unknown" = "microsoft-edge.desktop";
  };

  programs.firefox.enable = true;
  programs.git.config = {
    enable = true;
    init.defaultBranch = "main";
    user = {
      email = "taha-ibn-munawar@proton.me";
      name = "Taha ibn Munawar";
    };
  };
  programs.gnupg.agent.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      fuse3
      icu
      nss
      openssl
      curl
      expat
    ];
  };
  programs.ssh.startAgent = true;
  programs.steam = {
    enable = true;
    protontricks.enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
  # programs.ydotool.enable = true;
  programs.zsh = {
    enable = true;
    shellInit = ''
      source ${pkgs.antigen}/share/antigen/antigen.zsh
    '';
  };

  # in your home.nix
  nixpkgs.config.allowUnfreePredicate =
    pkg:
    builtins.elem (lib.getName pkg) [
      "joypixels"
    ];
  nixpkgs.config.joypixels.acceptLicense = true;

  # Configure keymap in X11
  # Not working :'(
  # services.displayManager.enable = true;

  # Sound
  security.rtkit.enable = true;
  security.wrappers = {
    ffmpeg = {
      # for kmsgrab to record screen in wayland
      source = "${pkgs.ffmpeg_6-full}/bin/ffmpeg";
      capabilities = "cap_sys_admin+ep";
      owner = "root";
      group = "root";
    };
  };
  services.pipewire = {
    enable = true; # if not already enabled
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # services.openvpn.servers = {
  #   homeVPN = {
  #     config = ''config /home/taham/Downloads/us-free-86.protonvpn.udp.ovpn'';
  #   };
  # };
  # services.displayManager.sddm.enable = true;
  # services.displayManager.sddm.wayland.enable = true;
  # services.desktopManager.plasma6.enable = true;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "24.11"; # Did you read the comment?

}
