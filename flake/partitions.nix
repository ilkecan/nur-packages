{
  ...
}:

let
  flakeModules = (import ../modules).flake;
in
{
  imports = [
    flakeModules.partitions-shared-inputs
  ];

  partitionedAttrs = {
    apps = "dev";
    checks = "dev";
    devShells = "dev";
  };

  partitions.dev = {
    extraInputsFlake = ./dev;
    module = ./dev;
    sharedInputs.enable = true;
  };
}
