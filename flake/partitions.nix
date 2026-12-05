{
  config,
  inputs,
  lib,
  ...
}:

{
  partitionedAttrs = {
    apps = "dev";
    checks = "dev";
    devShells = "dev";
  };

  partitions.dev = {
    extraInputsFlake = ./dev;
    # `./dev` declares the inputs it shares with the main flake only for its
    # own inputs to follow. The partition uses the main flake's copies instead,
    # so that both evaluations see the same values. For example,
    # `--override-input` then also reaches the partition, and outputs that both
    # use are evaluated once.
    extraInputs = lib.mapAttrs (name: _: lib.mkForce inputs.${name}) config.sharedInputs;
    module = ./dev;
  };
}
