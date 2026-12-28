{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Bootloader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.systemd-boot.configurationLimit = 10;
  boot.kernelPackages = pkgs.linuxPackages_latest;
  
  # Networking
  networking.hostName = "ocean";
  networking.networkmanager.enable = true;
   networking.nameservers = [
    "1.1.1.1#one.one.one.one"
    "1.0.0.1#one.one.one.one"
  ];

  networking.networkmanager.dns = "systemd-resolved";

  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNSOverTLS = "true";
      DNSSEC = "true";
      Domains = [ "~." ];
      FallbackDNS = [
        "1.1.1.1#one.one.one.one"
        "1.0.0.1#one.one.one.one"
      ];
    };
  };
  
  programs.mtr.enable = true;
   
  # Locale
  time.timeZone = "Asia/Baghdad";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";
  #Swap
    zramSwap = {
    enable = true;
    algorithm = "zstd";
    memoryPercent = 50;
  };
  
  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 4 * 1024; 
      priority = 0;    
    }
  ];

  # KDE
  services.xserver.enable = true;
  services.desktopManager.plasma6.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  services.xserver.xkb = {
  layout = "us,ara";
  options = "grp:win_space_toggle";
  };

  # Laptop input
  services.libinput.enable = true;
  
  # Auto garbage collection
  
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Allow unfree license packages
  
  nixpkgs.config.allowUnfree = true;
  
  # Tailscale
  services.tailscale = {
   enable = true;
   extraSetFlags = [ "--operator=ocean" ];

  };
 
  # Bash Aliases
  
    programs.bash.shellAliases = {
    rebuild = "sudo nixos-rebuild switch";
    copyconfig = "mkdir -p ~/nixos-config && cp -r /etc/nixos/* ~/nixos-config/";
  };

  # git
   programs.git = {
   enable = true;
   config = {
     init.defaultBranch = "main";
     user.name = "UnlikeHope";
     user.email = "ocean@ossh.dev";
     pull.rebase = true;
     push.autoSetupRemote = true;
   };
 };
  
  
  # Intel graphics
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics.enable = true;
  hardware.graphics.enable32Bit = true;
  hardware.graphics.extraPackages = with pkgs; [
    intel-media-driver
  ];

  # Audio
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  security.rtkit.enable = true;

  # Power management
  services.power-profiles-daemon.enable = true;
  services.thermald.enable = true;

  # User
  users.users.ocean = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
    ];
  };

  # Packages
  environment.systemPackages = with pkgs; [
    firefox
    vim
    wget
    curl
    gh
    fastfetch
    telegram-desktop
    btop
    discord
    android-tools
    scrcpy
    dig
    opencode
    nicotine-plus
  ];

  # Flakes
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # State version
  system.stateVersion = "26.11";
}
