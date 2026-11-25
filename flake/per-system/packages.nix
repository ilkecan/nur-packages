{
  lib,
  self,
  ...
}:

{
  perSystem =
    { config, pkgs, ... }:
    let
      packages = import "${self}/packages.nix" { inherit pkgs; };
    in
    {
      # Names from `packages.nix` and values from `legacyPackages`. Filtering
      # `legacyPackages` instead would evaluate every package.
      packages = lib.intersectAttrs packages config.legacyPackages;
    };
}
