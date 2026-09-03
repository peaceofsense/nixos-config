{ config, pkgs, ... }:

{

  # Enable the GNOME Desktop Environment.
  services = {
    desktopManager.gnome.enable = true; # Disable full GNOME
    displayManager.gdm.enable = false;

  };

  services = {
    desktopManager.plasma6.enable = false;
  };

  # Enable GNOME Keyring and PAM service (Needed) for login.
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;

  # Disable power-profiles-daemon.
  services.power-profiles-daemon.enable = false;

  # Display Manager Settings.
  services.displayManager = {
    # sessionPackages = [ pkgs.gnome.gnome-session.sessions ];
    sddm.enable = false;
  };

  # Extra udev rules for i2c devices.
  services.udev.extraRules = ''
    KERNEL=="i2c-[0-9]*", GROUP="i2c", MODE="0660"
  '';

  # X11 Keymap configuration.
  services.xserver.xkb = {
    layout = "de";
    variant = "";
  };

  # Samba service configuration.
  services.samba = {
    enable = true;
  };

  # Samba WS-Discovery Daemon configuration.
  services.samba-wsdd = {
    enable = true;
    openFirewall = true;
  };

  # Mount, trash and other drive functionalites
  services.gvfs.enable = true;
  services.udisks2.enable = true;

  # Interprocess communation system
  services.dbus.enable = true;

  # Thumbnail support for images
  services.tumbler.enable = true;

  # CUPS for printing documents.
  services.printing.enable = false;

  # Fix intel CPU throttling
  services.throttled = {
    enable = true;
  };

  # TLP for power management.
  services.tlp = {
    enable = false;
    settings = {
      START_CHARGE_THRESH_BAT0 = "75";
      STOP_CHARGE_THRESH_BAT0 = "80";
      START_CHARGE_THRESH_BAT1 = "75";
      STOP_CHARGE_THRESH_BAT1 = "80";
#      CPU_SCALING_GOVERNOR_ON_AC = "performance";
#      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
#      CPU_ENERGY_PERF_POLICY_ON_BAT = "power";
#      CPU_ENERGY_PERF_POLICY_ON_AC = "balanced_performance";
    };
  };

  services.auto-cpufreq.enable = true;
  services.auto-cpufreq.settings = {
    battery = {
       governor = "powersave";
       turbo = "never";
    };
    charger = {
       governor = "performance";
       turbo = "auto";
    };
  };

  # Enable xrdp service for remote desktop.
  services.xrdp = {
    enable = true;
    openFirewall = true;
  };

  services.fwupd.enable = true;

  services.blueman.enable = true;

  # OpenSSH daemon (commented out, enable if needed).
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = true;  # Only SSH keys if false
      PermitRootLogin = "no";          # No root login
      KbdInteractiveAuthentication = false;
    };
    # Optional: Restrict to specific users
    # allowUsers = [ "peaceofsense" ];
  };


#  services.syncthing = {
#    enable = true;
#    user = "peaceofsense";
#    openDefaultPorts = true;
#    dataDir = "/home/peaceofsense/Documents";
#    configDir = "/home/peaceofsense/.config/syncthing";
#    overrideDevices = true;
#    overrideFolders = true;
#    settings = {
#      devices = {
#        "android" = { id = "ZQ6VMEA-MAK25XR-JU6NIRF-D45J2SZ-G477RYW-F4Y7YYM-N5UKLVG-TRTFRAN"; };
#      };
#      folders = {
#        "vault" = {
#          path = "/home/peaceofsense/Documents/vault";
#          devices = [ "android" ];
#          type = "sendonly";
#          rescanIntervals = 900;
#          ignorePerms = false;
#        };
#      };
#    };
#  };

  #services.tailscale.enable = true;

  services.flatpak.enable = true;

  services.pulseaudio.enable = false;

  services.upower.enable = true;

  services.timesyncd.enable = true;



}
