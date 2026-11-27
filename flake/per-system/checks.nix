{
  lib,
  ...
}:

{
  imports = [
    ./checks/health-check.nix
    ./checks/platforms.nix
  ];

  perSystem =
    {
      config,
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
      checks = lib.mapAttrs' (name: lib.nameValuePair "package-${name}") ciPackages;
    };
}
