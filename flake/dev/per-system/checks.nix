{
  config,
  lib,
  ...
}:

let
  inherit (config) platforms;
in
{
  imports = [
    ./checks/health-check.nix
    ./checks/platforms.nix
    ./checks/pre-commit.nix
    ./checks/shared-inputs.nix
  ];

  perSystem =
    {
      config,
      system,
      ...
    }:
    let
      # Names from `flake/platforms.json`, so that a package that fails to
      # evaluate breaks only its own check.
      ciEntries = lib.filterAttrs (_: entry: entry.build) platforms.recorded.bySystem.${system};
      ciPackages = lib.intersectAttrs ciEntries config.packages;
    in
    {
      checks = lib.mapAttrs' (name: lib.nameValuePair "package-${name}") ciPackages;
    };
}
