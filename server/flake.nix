{
  description = "Multiflake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    opforjellyfin = {
      url = "github:nahieluniversal/opforjellyfin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { self, nixpkgs, opforjellyfin, ... }:
  let
    system = "x86_64-linux";
  in
  {
    nixosConfigurations = {
      server = nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit system opforjellyfin;
        };
        modules = [
          ./server/configuration.nix
        ];
      };
    };
  };
}