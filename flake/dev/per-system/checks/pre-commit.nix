{
  ...
}:

{
  perSystem =
    { config, ... }:
    {
      # Skips the `platforms` hook, which cannot evaluate the flake in the
      # sandbox. The `platforms` check verifies the generated file instead.
      checks.pre-commit = config.pre-commit.settings.run.overrideAttrs { env.SKIP = "platforms"; };
    };
}
