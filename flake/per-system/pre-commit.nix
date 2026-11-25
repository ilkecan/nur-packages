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
          flint.enable = true;
          nil.enable = true;
          nixf-diagnose.enable = true;
          nixfmt.enable = true;
        };
      };
    };
}
