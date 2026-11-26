{
  ...
}:

let
  flakeModules = (import ../../modules).flake;
in
{
  imports = [
    flakeModules.flint-git-hook
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      pre-commit.settings = {
        package = pkgs.prek;
        hooks = {
          comrak.enable = true;
          deadnix.enable = true;
          flint = {
            enable = true;
            # Reuses this flake's evaluation of the package.
            package = config.packages.flake-input-linter;
          };
          nil.enable = true;
          nixf-diagnose.enable = true;
          nixfmt.enable = true;
        };
      };
    };
}
