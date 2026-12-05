{
  inputs,
  ...
}:

{
  imports = [
    # Without a `default` flake module, this breaks `nix flake check`:
    # https://github.com/hercules-ci/flake-parts/pull/285
    # inputs.flake-parts.flakeModules.flakeModules
    inputs.flake-parts.flakeModules.modules
    inputs.flake-parts.flakeModules.partitions

    ./args.nix
    ./dev-reuse-pkgs.nix
    ./flake-modules.nix
    ./home-modules.nix
    ./modules.nix
    ./nixos-modules.nix
    ./partitions.nix
    ./per-system
    ./platforms.nix
    ./shared-inputs.nix
    ./systems.nix
  ];
}
