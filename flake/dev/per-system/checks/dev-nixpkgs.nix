{
  lib,
  self,
  ...
}:

let
  name = "dev-nixpkgs";

  lockedNixpkgs =
    file:
    let
      lock = lib.importJSON file;
    in
    lock.nodes.${lock.nodes.${lock.root}.inputs.nixpkgs};
in
{
  perSystem =
    { pkgs, ... }:
    {
      checks.${name} = pkgs.runCommand name { } (
        assert lib.assertMsg
          (lockedNixpkgs "${self}/flake.lock" == lockedNixpkgs "${self}/flake/dev/flake.lock")
          ''
            The `nixpkgs` entries of `flake.lock` and `flake/dev/flake.lock` differ.
            Run `nix run .#sync-dev-nixpkgs`.
          '';
        ''
          touch $out
        ''
      );
    };
}
