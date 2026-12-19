{
  description = "yes";

  inputs = {
    nixpkgsStable.url = "nixpkgs/nixos-26.11"; # Change this to update version
    nixpkgsUnstable.url = "nixpkgs/nixos-unstable";
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgsStable";
    };
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgsStable";
    };
    openlca-nix = {
      url = "github:peaceofsense/openlca-nix";
      inputs.nixpkgs.follows = "nixpkgsUnstable";
    };
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgsUnstable";
    };
    limusic = {
      url = "github:davidvanderklay/limusic-nix";
      inputs.nixpkgs.follows = "nixpkgsUnstable";
    };
  };

  outputs =
  { self, nixpkgsStable, nixpkgsUnstable, nixos-hardware, home-manager, zen-browser, antigravity-nix, limusic, ... } @ inputs:
    let
      lib = nixpkgsStable.lib; # It is like pass nixpkgs to this var
      system = "x86_64-linux";
      #lib-un = inputs.nixpkgUnstable.lib;
      pkgs = import nixpkgsStable {
        inherit system;
        config.allowUnfree = true;
      };

      pkgsUnstable = import nixpkgsUnstable {
        inherit system;
        config.allowUnfree = true;
      };
      username = "peaceofsense";
    in {

    nixosConfigurations = {
      monolith = lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/monolith/configuration.nix
          nixos-hardware.nixosModules.lenovo-thinkpad-t480

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = false;
            home-manager.extraSpecialArgs = {
              inherit inputs;
            };
            home-manager.users.peaceofsense = import ./hosts/monolith/home.nix;

          }

          {
            environment.systemPackages = [
            inputs.zen-browser.packages.${system}.default
            #inputs.openlca-nix.packages.${system}.default
            antigravity-nix.packages.x86_64-linux.default # Base App
            antigravity-nix.packages.x86_64-linux.google-antigravity-ide # IDE
            antigravity-nix.packages.x86_64-linux.google-antigravity-cli # CLI
            ];
          }


        ];

        specialArgs = {
          inherit username;
          inherit pkgsUnstable;
          inherit inputs;
        };
      };
    };
  };

}
