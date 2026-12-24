{
  description = "Multiflake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    opforjellyfin = {
      url = "github:nahieluniversal/opforjellyfin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae = {
      url = "github:vicinaehq/vicinae";
    };
    twintaillauncher = {
      url = "github:axioncs/twintaillauncher-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-alien = {
      url = "github:thiagokokada/nix-alien";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, zen-browser, opforjellyfin, vicinae, twintaillauncher, nix-alien, ... }:
  let
    system = "x86_64-linux";
  in
  {
    nixosConfigurations = {
      laptop = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit system zen-browser opforjellyfin vicinae twintaillauncher nix-alien;
        };
        modules = [
          ./laptop/configuration.nix
          {
            specialisation."hypervisor".configuration = {
              imports = [
                ./modules/hv/module.nix
              ];
            };
            specialisation."no-hv".configuration = {
            };
          }
        ];
      };
    };
  };
}