{
  lib,
  ...
}:

{
  perSystem =
    { config, pkgs, ... }:
    {
      pre-commit.settings.hooks.flint = lib.mapAttrs (_: lib.mkDefault) {
        name = "flint";
        description = "Fail if flake.lock locks multiple versions of the same repository";
        package =
          pkgs.nur.repos.ilkecan.flake-input-linter
            or (pkgs.callPackage ../../packages/flake-input-linter/package.nix { });
        entry = "${lib.getExe config.pre-commit.settings.hooks.flint.package} --fail-if-multiple-versions";
        files = "^flake\\.(nix|lock)$";
        pass_filenames = false;
      };
    };
}
