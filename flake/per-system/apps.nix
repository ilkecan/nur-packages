{
  ...
}:

{
  imports = [
    ./apps/ci.nix
    ./apps/update-platforms.nix
  ];

  perSystem =
    { config, ... }:
    {
      apps.default = config.apps.ci;
    };
}
