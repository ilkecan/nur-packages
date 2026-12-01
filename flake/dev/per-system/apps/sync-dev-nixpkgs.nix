{
  lib,
  ...
}:

let
  name = "sync-dev-nixpkgs";
in
{
  perSystem =
    { pkgs, ... }:
    let
      program = pkgs.writeShellApplication {
        inherit name;

        text = ''
          cd "$(git rev-parse --show-toplevel)"
          # shellcheck disable=SC2016 # a Nix expression
          nixpkgs=$(nix eval --raw --impure --expr '
            let
              lock = builtins.fromJSON (builtins.readFile ./flake.lock);
            in
            builtins.flakeRefToString lock.nodes.''${lock.nodes.''${lock.root}.inputs.nixpkgs}.locked
          ')

          nix flake lock ./flake/dev --override-input nixpkgs "$nixpkgs"
        '';
      };
    in
    {
      apps.${name} = {
        program = lib.getExe program;
        meta.description = "Lock the dev partition's nixpkgs to the main flake's";
      };
    };
}
