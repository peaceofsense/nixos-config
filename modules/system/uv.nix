{ config, pkgs, pkgsUnstable, inputs, ... }: {

  # List packages installed in system profile.

  environment.systemPackages =
    (with pkgsUnstable; [
      uv
      cbc
      openjdk
      graphviz


    ])

    ++

    (with pkgs; [

  ]);

  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib # libstdc++.so.6 (numpy, pandas, scipy, etc.)
      zlib
      openssl
      libffi
      eccodes
      glib
      libGL
      fontconfig
      xorg.libX11
    ];
  };
}
