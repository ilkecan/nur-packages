{
  config,
  lib,
  ...
}:

let
  inherit (config) platforms;
in
{
  perSystem =
    {
      config,
      pkgs,
      system,
      ...
    }:
    {
      apps = {
        ci = {
          program = lib.getExe (
            import ./apps/ci.nix {
              inherit
                pkgs
                ;
            }
          );
          meta.description = "CI check using nix-fast-build";
        };
        default = config.apps.ci;
        update-platforms = {
          program = lib.getExe (import ./apps/update-platforms.nix { inherit pkgs system; });
          meta = {
            description = "Regenerate flake/platforms.json";
            # Exposed so that the program evaluates it at run time, from the
            # working tree. Per package, like the `meta.platforms` and
            # `meta.hydraPlatforms` it is derived from, even though its readers
            # look up one system at a time.
            inherit (platforms.evaluated) byPackage;
          };
        };
      };
    };
}
