{
  description = "Multiflake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    opforjellyfin = {
      url = "github:nahieluniversal/opforjellyfin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    vicinae = {
      url = "github:vicinaehq/vicinae";
    };
  };

  outputs = { self, nixpkgs, opforjellyfin, vicinae, ... }:
  let
    system = "x86_64-linux";
  in
  {
    nixosConfigurations = {
      server = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit system opforjellyfin vicinae;
        };
        modules = [
          ./server/configuration.nix
        ];
      };
    };
  };
}