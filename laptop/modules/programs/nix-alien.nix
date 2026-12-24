{ pkgs, system, nix-alien, ... }:
{
  environment.systemPackages = [
    (nix-alien.packages.${system}.default)
  ];
}
