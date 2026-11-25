{
  lib,
  ...
}:

{
  perSystem =
    { config, pkgs, ... }:
    let
      packages = import ../../packages.nix { inherit pkgs; };
    in
    {
      pre-commit.settings.hooks.flint = lib.mapAttrs (_: lib.mkDefault) {
        name = "flint";
        description = "Fail if flake.lock locks multiple versions of the same repository";
        package = pkgs.nur.repos.ilkecan.flake-input-linter or packages.flake-input-linter;
        entry = "${lib.getExe config.pre-commit.settings.hooks.flint.package} --fail-if-multiple-versions";
        files = "^flake\\.(nix|lock)$";
        pass_filenames = false;
      };
    };
}
