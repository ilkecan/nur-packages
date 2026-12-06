{
  lib,
  ...
}:

{
  perSystem =
    { config, ... }:
    {
      # Skips the hooks that run Nix, which is not available in the build
      # sandbox. The checks named after them verify their files during
      # evaluation instead.
      checks.pre-commit = config.pre-commit.settings.run.overrideAttrs {
        env.SKIP = lib.concatStringsSep "," [
          "package-platforms"
          "partitions-shared-inputs"
        ];
      };
    };
}
