{ config, pkgs, lib, ... }:

{
  # Bootloader.
  boot.loader.grub = {
    enable = true;
    device = "nodev";
    efiSupport = true;
    useOSProber = true;
    memtest86.enable = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [ "uinput" "usbhid" "joydev" ];
  boot.kernelParams = [ "sched=bore" "clearcpuid=umip" ];
  services.udev.extraRules = ''
    # Input devices
    KERNEL=="uinput", MODE="0660", GROUP="input"
    
    # USB devices - General access
    SUBSYSTEM=="usb", GROUP="plugdev", MODE="0660"
    SUBSYSTEM=="usb_device", GROUP="plugdev", MODE="0660"
    SUBSYSTEM=="usb", ATTRS{idVendor}=="057e", ATTRS{idProduct}=="3000", MODE="0666"
    
    # USB storage
    SUBSYSTEM=="usb_device", ENV{DEVTYPE}=="usb_device", GROUP="plugdev", MODE="0660"
    KERNEL=="sd?", SUBSYSTEM=="block", GROUP="plugdev", MODE="0660"
    
    # USB serial devices
    SUBSYSTEM=="tty", ATTRS{idVendor}=="*", GROUP="plugdev", MODE="0660"
    
    # Generic USB monitoring
    KERNEL=="usbmon*", GROUP="plugdev", MODE="0640"
    #SW2
    ATTRS{idVendor}=="057e", MODE="0666", GROUP="users"
  '';
  services.udev.packages = [
    pkgs.ydotool
  ];
  # Networking
  networking.hostName = "laptop";
  networking.networkmanager.enable = true;
  networking.firewall.allowedTCPPorts = [ 22 80 443 1401 2200 2234 8111 39380 47984 47989 47990 48010 53317 53318 ];
  networking.firewall.allowedUDPPorts = [ 53 1194 1195 1196 1197 1300 1301 1302 1303 1400 2234 39380 47984 47989 47990 48010 53317 53318 ];
  networking.nameservers = [ "85.208.114.51#dns.xdp.es" "2a0e:97c0:c40::51#dns.xdp.es" ];
  #networking.extraHosts = ''
  #  0.0.0.0 paradise-s1.battleye.com
  #  0.0.0.0 test-s1.battleye.com
  #  0.0.0.0 paradiseenhanced-s1.battleye.com
  #'';
  networking.firewall.checkReversePath = false;
  services.resolved = {
    enable = true;
    settings.Resolve = {
      DNS = [ "85.208.114.51#dns.xdp.es" "2a0e:97c0:c40::51#dns.xdp.es" ];
      DNSOverTLS = "yes";
      DNSSEC = "allow-downgrade";
    };
  };
   # Laptop Lid Config (Comment to enable suspend on lid close)
   services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchDocked = "ignore";
   };
  services.xserver.enable = true;
  #OpenSSH
  services.openssh.enable = true;
  # Timezone and locale
  time.timeZone = "Europe/Madrid";
  i18n.defaultLocale = "es_ES.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "es_ES.UTF-8";
    LC_IDENTIFICATION = "es_ES.UTF-8";
    LC_MEASUREMENT = "es_ES.UTF-8";
    LC_MONETARY = "es_ES.UTF-8";
    LC_NAME = "es_ES.UTF-8";
    LC_NUMERIC = "es_ES.UTF-8";
    LC_PAPER = "es_ES.UTF-8";
    LC_TELEPHONE = "es_ES.UTF-8";
    LC_TIME = "es_ES.UTF-8";
  };
  nix.settings.cores = 4;
  i18n.inputMethod = {  
    enable = true;
    type = "fcitx5";
    fcitx5 = {
      addons = with pkgs; [
        fcitx5-mozc
        fcitx5-gtk
      ];
      waylandFrontend = true;
    };
  };
  console.keyMap = "es";

  # Nix settings
  nixpkgs.config.allowUnfree = true;
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
    substituters = [ "https://vicinae.cachix.org" ];
    trusted-public-keys = [ "vicinae.cachix.org-1:1kDrfienkGHPYbkpNj1mWTr7Fm1+zcenzgTizIcI3oc=" ];
    allowed-users = [ "olivernix" "root" ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Security
  security.polkit.enable = true;
  security.rtkit.enable = true;

  # Storage
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = [ "/home" ];
    interval = "weekly";
  };
  services.tailscale.enable = true;
  virtualisation = {
    podman = {
      enable = true;
    };
    docker = {
      enable = true;
    };
  };
#Appimage support
programs.appimage.enable = true;
programs.appimage.binfmt = true;
programs.appimage.package = pkgs.appimage-run.override 
{
  extraPkgs = pkgs: 
  [
    pkgs.icu
    pkgs.zstd
    pkgs.libepoxy
#   pkgs.openssl_4_0
  ]; 
};
services.gvfs.enable = true;
programs.fuse.userAllowOther = true;
programs.nix-ld = {
    enable = true;
    libraries = [
      pkgs.icu
      pkgs.webkitgtk_4_1
    ];
};
  # State version
  system.stateVersion = "25.11";
}
