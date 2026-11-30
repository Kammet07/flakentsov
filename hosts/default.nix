{
  inputs,
  lib,
  ...
}:
{
  flake.nixosConfigurations = {
    astuf = lib.nixosSystem {
      specialArgs = { inherit inputs; };
      modules = [ ./astuf ];
    };
  };
}
