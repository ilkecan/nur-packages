{
  lib,
  withSystem,
  ...
}:

{
  # The `dev` partition normally instantiates its own nixpkgs, because the main
  # flake's `pkgs` reject unfree packages. But `NIXPKGS_ALLOW_UNFREE=1` in
  # impure evaluation allows unfree packages in every nixpkgs instance. In that
  # case the partition reuses the main flake's `pkgs` and `legacyPackages`. A
  # command that evaluates outputs of both, like `nix flake check`, then
  # instantiates nixpkgs only once.
  #
  # The partition's own definitions of both are then ignored.
  config = lib.mkIf (builtins.getEnv "NIXPKGS_ALLOW_UNFREE" == "1") {
    partitions.dev.module.perSystem =
      { system, ... }:
      {
        options = {
          _module.args = lib.mkOption {
            apply = args: args // { pkgs = withSystem system ({ pkgs, ... }: pkgs); };
          };
          legacyPackages = lib.mkOption {
            apply = _: withSystem system ({ config, ... }: config.legacyPackages);
          };
        };
      };
  };
}
