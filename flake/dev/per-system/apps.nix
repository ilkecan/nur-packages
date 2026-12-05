{
  ...
}:

{
  imports = [
    ./apps/build-checks.nix
    ./apps/ci.nix
    ./apps/nur-eval.nix
    ./apps/sync-shared-inputs.nix
    ./apps/update
    ./apps/update-inputs.nix
    ./apps/update-platforms.nix
  ];

  perSystem =
    { config, ... }:
    {
      apps.default = config.apps.ci;
    };
}
