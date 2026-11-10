{
  config,
  pkgs,
  options,
  inputs,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    inputs.sops-nix.nixosModules.sops
  ];

  sops.defaultSopsFile = ./secrets/secrets.yaml;
  sops.defaultSopsFormat = "yaml";
  sops.age.keyFile = "/home/evelynvds/.config/sops/age/keys.txt";

  networking.hostName = "ShadowBoosterPC";
  zsh.enable = true;

  nix = {
    settings.experimental-features = [
      "nix-command"
      "flakes"
    ];
    settings.auto-optimise-store = true;
  };

  hardware = {
    graphics.enable = true;
    nvidia = {
      nvidiaSettings = true;
      modesetting.enable = true;
      powerManagement.enable = false;
      powerManagement.finegrained = false;
      open = false;
      package = config.boot.kernelPackages.nvidiaPackages.legacy_580;
    };
    bluetooth.enable = true;
  };

  # Bootloader.
  boot = {
    #boot.kernelPackages = pkgs.linuxPackages_latest;
    loader.grub = {
      enable = true;
      device = "/dev/nvme0n1";
      useOSProber = true;
    };
  };

  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [
      8080
    ];
  };

  # Localization
  time.timeZone = "Europe/Amsterdam";
  i18n.defaultLocale = "en_GB.UTF-8";
  i18n.extraLocaleSettings = {
    LANGUAGE = "en_GB.UTF-8";
    LC_ALL = "en_GB.UTF-8";
    LC_ADDRESS = "nl_NL.UTF-8";
    LC_IDENTIFICATION = "nl_NL.UTF-8";
    LC_MEASUREMENT = "nl_NL.UTF-8";
    LC_MONETARY = "nl_NL.UTF-8";
    LC_NAME = "nl_NL.UTF-8";
    LC_NUMERIC = "nl_NL.UTF-8";
    LC_PAPER = "nl_NL.UTF-8";
    LC_TELEPHONE = "nl_NL.UTF-8";
    LC_TIME = "nl_NL.UTF-8";
  };

  # Window server
  services.xserver.videoDrivers = [
    "nvidia"
    "amdgpu"
  ];
  desktop.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Printing
  services.printing.enable = true;

  # Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  #virtualisation.virtualbox.host.enable = true;

  services.ratbagd.enable = true;
  services.power-profiles-daemon.enable = true;
  services.xserver.desktopManager.retroarch.enable = true;
  zramSwap.enable = true;
  services.sysstat.enable = true;

  services.pcscd.enable = true;

  programs = {
    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
    wireshark.enable = true;
    #wireshark.dumpcap.enable = true;
    #tcpdump.enable = true; # for networking challenge TCP Hack
    partition-manager.enable = true;
    kdeconnect.enable = true;
    steam = {
      enable = true;
      remotePlay.openFirewall = true;
      #dedicatedServer.openFirewall = true;
    };
    java.enable = true;
    nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 14d --keep 5";
      flake = "/etc/nixos";
    };
    droidcam.enable = true;
  };

  services.languagetool.enable = true;

  minecraft-server.enable = false;
  nix.settings.trusted-users = [
    "root"
    "evelynvds"
  ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.evelynvds = {
    isNormalUser = true;
    description = "Evelyn";
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.zsh;
    packages = with pkgs; [
      kdePackages.kdeconnect-kde
      r2modman
      # owmods-gui
      # owmods-cli

      kdePackages.kate
      kdePackages.filelight
      kdePackages.kdenlive
      kdePackages.partitionmanager
      kdePackages.ksystemlog
      kdePackages.kcalc
      telegram-desktop
      signal-desktop

      #Coding
      helix # text editor
      vscodium # ide
      statix # nix linter
      wireshark
      devenv
      # wine-mono

      pkg-config

      #Terminal
      fastfetch # system info
      shellcheck

      #Gaming
      discord # chat
      steam # games
      prismlauncher # minecraft
      mcrcon # talking to minecraft
      airshipper

      #Work
      libreoffice # office
      thunderbird # mail
      teams-for-linux

      #internet
      firefox # browser

      #Rest
      fwupd
      obs-studio # recording software
      gimp # photo editing
      spotify # music
      vlc # videos player
      nvd # see what happend between builds
      _7zz # 7z extraction tool
      piper

      #Words
      hunspell
      hunspellDicts.nl_NL
      hunspellDicts.en_GB-ize
      hyphen
      mythes
      languagetool
      fasttext
      audacity
    ];
  };

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libX11
      libXext
      libXrender
      libXi
      libXtst
      libXrandr
      libXcursor
      libXinerama
      libXcomposite
      libXfixes
      libxcb
      fontconfig
      freetype
    ];
  };

  # Allow unfree packages
  nixpkgs.config = {
    allowUnfree = true;
    packageOverrides = pkgs: {
      unstable = import <nixos-unstable> {
        inherit (config.nixpkgs) config;
      };
      stable = import <nixos-25.11> {
        inherit (config.nixpkgs) config;
      };
    };
  };

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    xwayland
    git
    home-manager
    sops
    nix-output-monitor
    tree
  ];

  #fonts
  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.hack
      vista-fonts
    ];
    fontconfig = {
      defaultFonts = {
        serif = [ "hackNerdFont" ];
        sansSerif = [ "hackNerdFont" ];
        monospace = [ "hackNerdFont" ];
      };
    };
  };

  system.autoUpgrade = {
    enable = true;
    flake = inputs.self.outPath;
    flags = [
      "--update-input"
      "nixpkgs"
      "-L" # prints logs
    ];
    allowReboot = true;
    dates = "daily";
    rebootWindow = {
      lower = "04:00";
      upper = "07:00";
    };
  };

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # system.copySystemConfiguration = false;

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "22.11"; # Did you read the comment?

}
