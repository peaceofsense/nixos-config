{ config, pkgs, inputs, ... }:

{
  # Enable KDE Connect
  programs.kdeconnect.enable = true;

  # Enable Hyprland with XWayland support
  programs.hyprland = {
    enable = true;
    withUWSM = false; # Failed attempt to make it work
    xwayland.enable = true;
  };

  programs.niri.enable = true;

  # Install programs
  programs.firefox.enable = true;

  # thunar
  programs.thunar.enable = false;
  programs.thunar.plugins = with pkgs.xfce; [
    thunar-archive-plugin
    thunar-volman
  ];
  programs.xfconf.enable = true; # Thunar remembers the setting


  # Enable Neovim and set it as the default editor
  programs.neovim = {
    enable = true;
    defaultEditor = true;
  };

  programs.gnupg.agent = {
    enable = true;
    enableSSHSupport = true;
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # Add any missing dynamic libraries for unpacked
  ];

  programs.virt-manager.enable = true;

  # Enable Steam
  programs.steam = {
    enable = false;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true;
  };

  programs.gamemode.enable = false;

  programs.dconf.enable = true;

  programs.evince.enable = true; # PDF thumbnail

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    # Add specific libraries if the binary fails (e.g., glibc, libX11)
  ];

}
