{
  lib,
  self,
  ...
}:

let
  rootInputs =
    file:
    let
      lock = lib.importJSON file;
    in
    lib.mapAttrs (_: node: lock.nodes.${node}) lock.nodes.${lock.root}.inputs;

  main = rootInputs "${self}/flake.lock";
  dev = rootInputs "${self}/flake/dev/flake.lock";
in
{
  # Typed `raw` because only this module sets it, and type checks would only
  # slow down evaluation.
  options.sharedInputs = lib.mkOption {
    type = lib.types.raw;
    internal = true;
    readOnly = true;
    description = ''
      The inputs that both `flake.lock` and `flake/dev/flake.lock` lock at
      their root, each with its two lock entries.
    '';
  };

  config.sharedInputs = lib.mapAttrs (name: node: {
    main = node;
    dev = dev.${name};
  }) (lib.intersectAttrs dev main);
}
