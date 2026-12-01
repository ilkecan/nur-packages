{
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
    # `./dev` declares `nixpkgs` only for its inputs to follow. Its copy is a
    # separate value even at the same revision, so nixpkgs would be
    # instantiated twice.
    extraInputs.nixpkgs = lib.mkForce inputs.nixpkgs;
    module = ./dev;
  };
}
