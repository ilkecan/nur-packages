{
  config,
  lib,
  ...
}:

let
  name = "shared-inputs";

  differing = lib.attrNames (
    lib.filterAttrs (_: nodes: nodes.main.locked != nodes.dev.locked) config.sharedInputs
  );
in
{
  perSystem =
    { pkgs, ... }:
    {
      checks.${name} = pkgs.runCommand name { } (
        assert lib.assertMsg (differing == [ ]) ''
          `flake.lock` and `flake/dev/flake.lock` lock these inputs differently: ${lib.concatStringsSep ", " differing}.
          Run `nix run .#sync-shared-inputs`.
        '';
        ''
          touch $out
        ''
      );
    };
}
