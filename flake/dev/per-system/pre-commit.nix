{
  lib,
  ...
}:

let
  flakeModules = (import ../../../modules).flake;
in
{
  imports = [
    flakeModules.flint-git-hook
  ];

  perSystem =
    { config, pkgs, ... }:
    {
      pre-commit = {
        # Replaced by `checks.pre-commit`, which skips the hooks that run Nix.
        check.enable = false;
        settings = {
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
            platforms = {
              enable = true;
              entry = config.apps.update-platforms.program;
              pass_filenames = false;
              # The generated file's inputs and generator, plus the file itself
              # so that hand edits and merge conflicts get regenerated.
              files = "^(${
                lib.concatStringsSep "|" [
                  "flake\\.lock"
                  "flake/platforms\\.(json|nix)"
                  "flake/systems\\.nix"
                  "flake/dev/per-system/apps/update-platforms\\.nix"
                  "packages/[^/]+/package\\.nix"
                ]
              })$";
              raw.include_deleted = true;
              # TODO: uncomment once git-hooks.nix has a967d66 (2026-11-25).
              # formatter = false;
            };
            shared-inputs = {
              enable = true;
              entry = config.apps.sync-shared-inputs.program;
              pass_filenames = false;
              # The inputs and generator of `flake/dev/flake.lock`, plus the
              # file itself so that hand edits of its shared entries get
              # reverted.
              files = "^(${
                lib.concatStringsSep "|" [
                  "flake\\.lock"
                  "flake/dev/flake\\.(lock|nix)"
                  "flake/shared-inputs\\.nix"
                  "flake/dev/per-system/apps/sync-shared-inputs\\.nix"
                ]
              })$";
            };
          };
        };
      };
    };
}
