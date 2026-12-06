{
  lib,
  ...
}:

{
  perSystem =
    { config, ... }:
    {
      # Skips the hooks that run Nix, which is not available in the build
      # sandbox. The checks with the same names verify their files during
      # evaluation instead.
      checks.pre-commit = config.pre-commit.settings.run.overrideAttrs {
        env.SKIP = lib.concatStringsSep "," [
          "platforms"
          "partitions-shared-inputs"
        ];
      };
    };
}
