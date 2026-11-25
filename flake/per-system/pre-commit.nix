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
    { pkgs, ... }:
    {
      pre-commit.settings = {
        package = pkgs.prek;
        hooks = {
          comrak.enable = true;
          deadnix.enable = true;
          # flake-checker.enable = true; # https://github.com/DeterminateSystems/flake-checker/issues/233
          flint.enable = true;
          nil.enable = true;
          nixf-diagnose.enable = true;
          nixfmt.enable = true;
        };
      };
    };
}
