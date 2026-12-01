{
  config,
  lib,
  ...
}:

let
  name = "platforms";
in
{
  perSystem =
    { pkgs, system, ... }:
    let
      # Only this system's entries, because CI evaluates the checks of every
      # system.
      expected = config.platforms.evaluated.bySystem.${system};
      actual = config.platforms.recorded.bySystem.${system};
      stale = lib.filter (
        name:
        builtins.addErrorContext "while checking the platforms of package '${name}'" (
          expected.${name} or null != actual.${name} or null
        )
      ) (lib.attrNames (expected // actual));
    in
    {
      checks.${name} = pkgs.runCommand name { } (
        assert lib.assertMsg (stale == [ ]) ''
          `flake/platforms.json` is out of date for ${system}: ${lib.concatStringsSep ", " stale}
          Run `nix run .#update-platforms`.
        '';
        ''
          touch $out
        ''
      );
    };
}
