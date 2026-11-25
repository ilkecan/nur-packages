{
  lib,
  self,
  ...
}:

{
  perSystem =
    {
      config,
      lib',
      pkgs,
      system,
      ...
    }:
    let
      # Which checks exist depends on each package's `meta`, so a package that
      # fails before that (e.g. a missing `callPackage` argument or a `throw` in
      # its expression) breaks every check, not just its own.
      ciPackages = lib.filterAttrs (
        _: package:
        lib.meta.availableOn { inherit system; } package
        && lib.elem system (package.meta.hydraPlatforms or [ system ])
      ) config.packages;
    in
    {
      checks = {
        health-check = import ./checks/health-check.nix {
          inherit
            config
            lib
            lib'
            pkgs
            self
            ;
        };
      }
      // lib.mapAttrs' (name: lib.nameValuePair "${name}-package") ciPackages;
    };
}
