{
  imports = [
    #./hypr
    ./obsidian.nix
    ./starship
  ];

  programs.btop = {
    enable = true;
  };

}
