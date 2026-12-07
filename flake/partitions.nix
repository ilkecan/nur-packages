{
  lib,
  ...
}:

let
  flakeModules = (import ../modules).flake;
in
{
  imports = [
    flakeModules.partitions-shared-inputs
    flakeModules.partitions-shared-per-system
  ];

  partitionedAttrs = {
    apps = "dev";
    checks = "dev";
    devShells = "dev";
  };

  partitions.dev = {
    extraInputsFlake = ./dev;
    module = ./dev;

    # The inputs of `dev/flake.nix` can't follow the main flake's, so some are
    # declared in both flakes. This keeps their revisions in sync and makes the
    # partition use the ones from the main flake.
    sharedInputs.enable = true;

    # The partition normally instantiates its own nixpkgs, because the main
    # flake's `pkgs` reject unfree packages. But `NIXPKGS_ALLOW_UNFREE=1` in
    # impure evaluation allows unfree packages in every nixpkgs instance. In
    # that case the partition uses the main flake's `pkgs` and
    # `legacyPackages`. A command that evaluates outputs of both, like `nix
    # flake check`, then instantiates nixpkgs only once.
    sharedPerSystem = lib.mkIf (builtins.getEnv "NIXPKGS_ALLOW_UNFREE" == "1") {
      moduleArgs = [ "pkgs" ];
      options = [ "legacyPackages" ];
    };
  };
}
