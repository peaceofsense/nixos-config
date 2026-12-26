# Use your harware-configuration.nix

{ config, pkgs, pkgsUnstable, lib, ... }:

{
  imports =
    [
      ./hardware-configuration.nix
      ../../modules/system/fonts.nix
      ../../modules/system/packages.nix
      ../../modules/system/pipewire.nix
      ../../modules/system/programs.nix
      ../../modules/system/services.nix
      ../../modules/system/greetd.nix
      ../../modules/system/users.nix
      ../../modules/system/uv.nix
      #../../modules/system/stylix.nix

    ];

  home-manager.backupFileExtension = "backup";

  # Bootloader.
  #boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.grub.enable = true;
  boot.loader.grub.useOSProber = true;
  boot.loader.grub.devices = [ "nodev" ] ;
  boot.loader.grub.efiSupport = true;
  #boot.loader.grub.theme = # No build step needed
  #  pkgs.fetchFromGitHub {
  #    owner = "shvchk";
  #    repo = "fallout-grub-theme";
  #    rev = "80734103d0b48d724f0928e8082b6755bd3b2078";
  #    sha256 = "sha256-7kvLfD6Nz4cEMrmCA9yq4enyqVyqiTkVZV5y4RyUatU=";
  #};

  # Kernel modules load
  # boot.extraModulePackages = [ config.boot.kernelModules.ddcci-driver ];
  boot.kernelModules = [ "kvm-amd" "kvm-intel" "v4l2loopback" "msr"]; # "i2c-dev" "ddcci_backlight"];
  boot.extraModulePackages = [ pkgs.linuxPackages.v4l2loopback ];
  boot.extraModprobeConfig = ''
    options v4l2loopback exclusive_caps=1 card_label="Virtual Webcam"
  '';

  # Swap fileSystems
  #swapDevices = [
  #  { device = "/swapfile";
  #    size = 8192 * 2; # MB
  #    priority = 16;
  #  }
  #];


  # Disable waiting for NetworkManager to be online (speeds up boot)
  systemd.services.NetworkManager-wait-online.enable = false;

  # Wireless (Uncomment if using Wi-Fi with wpa_supplicant)
  # networking.wireless.enable = true;

  # Hostname Configuration
  networking.hostName = "monolith";

  # Network Configuration
  #networking.networkmanager.enable = true;

  networking.networkmanager = {
    enable = true;
    wifi.scanRandMacAddress = true;
    plugins = [ pkgs.networkmanager-openvpn ];
  };

  # Force random MAC for connections
  environment.etc."NetworkManager/conf.d/00-mac-randomization.conf".text = ''
    [device]
    wifi.scan-rand-mac-address=yes

    [connection-mac-randomization]
    # Randomize MAC for every ethernet connection
    ethernet.cloned-mac-address=random

    # Generate a random MAC for each Wi-Fi and associate the two permanently.
    wifi.cloned-mac-address=stable
  '';

  networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";
  networking.nameservers = [ "1.1.1.1" "8.8.8.8" ];
  # networking.proxy.default = "http://user:password@proxy:port/";  # Uncomment if needed

  # Open ports in the firewall.
  networking.firewall.enable = true;
  networking.firewall.allowPing = true;
  networking.firewall.trustedInterfaces = [ "tun0" "wg0" ];
  networking.firewall.allowedTCPPorts = [ 53317 ]; #  53317 - LocalSend
  networking.firewall.allowedUDPPorts = [ 53317 51820 ]; # 51820 for eduVPN
  networking.firewall.checkReversePath = "loose";


  # Hardware Configuration
  hardware.bluetooth.enable = true;
  hardware.logitech.wireless.enable = true;
  #hardware.logitech.wireless.enableGraphical = true;

  # Enable I2C
  hardware.i2c.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "de_DE.UTF-8";
    LC_IDENTIFICATION = "de_DE.UTF-8";
    LC_MEASUREMENT = "de_DE.UTF-8";
    LC_MONETARY = "de_DE.UTF-8";
    LC_NAME = "de_DE.UTF-8";
    LC_NUMERIC = "de_DE.UTF-8";
    LC_PAPER = "de_DE.UTF-8";
    LC_TELEPHONE = "de_DE.UTF-8";
    LC_TIME = "de_DE.UTF-8";
  };

  environment.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    NIXOS_OZONE_WL = "1";
    XDG_CURRENT_DESKTOP = "niri";  # helps portals identify the compositor
  };

  # Default shells
  environment.shells = with pkgs; [bash fish];
  users.defaultUserShell = pkgs.fish;
  programs.fish.enable = true;

  # OpenGL Graphics and Video Acceleration
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # Optimized for Kaby Lake R (T480) # remove when on AMD
      intel-vaapi-driver # Fallback for older apps
      libvdpau-va-gl     # Translation layer
    ];
  };

  # Virtualization
  users.groups.libvirtd.members = ["peaceofsense"];
  # Enable this to virtualize
  virtualisation.waydroid.enable = true;
  virtualisation.waydroid.package = pkgs.waydroid-nftables;
  virtualisation.virtualbox.host.enable = false;
  virtualisation.libvirtd.enable = false;

  virtualisation.spiceUSBRedirection.enable = true;
  virtualisation.docker.enable = true;


  # Configure console keymap
  console.keyMap = "de";

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  fileSystems."/mnt/share" = {
    device = "//131.188.251.29";
    fsType = "cifs";
    options = let
      # this line prevents hanging on network split
      automount_opts = "x-systemd.automount,noauto,x-systemd.idle-timeout=60,x-systemd.device-timeout=5s,x-systemd.mount-timeout=5s";

    in ["${automount_opts},credentials=/etc/nixos/smb-secrets"];
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-wlr
      xdg-desktop-portal-gnome
    ];
    config = {
      common.default = "gtk";
      gnome.default = "gnome;gtk";
      niri.default = lib.mkForce "gtk;wlr";
    };
  };

  # Enable automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };

  # Hyprland build cache for flake
  nix.settings = {
    substituters = ["https://hyprland.cachix.org"];
    trusted-substituters = ["https://hyprland.cachix.org"];
    trusted-public-keys = ["hyprland.cachix.org-1:a7pgxzMz7+chwVL3/pzj6jIBMioiJM7ypFP8PwtkuGc="];
  };

  # Polkit
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (
        subject.isInGroup("users")
          && (
            action.id == "org.freedesktop.login1.reboot" ||
            action.id == "org.freedesktop.login1.reboot-multiple-sessions" ||
            action.id == "org.freedesktop.login1.power-off" ||
            action.id == "org.freedesktop.login1.power-off-multiple-sessions"
          )
        )
      {
        return polkit.Result.YES;
      }
    });
  '';

  nix.settings.download-buffer-size = 524288000;

  system.stateVersion = "25.05"; # Did you read the comment?

  nix.settings.experimental-features = [ "nix-command" "flakes" ];
}
