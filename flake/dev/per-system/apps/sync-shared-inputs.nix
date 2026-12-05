{
  config,
  lib,
  ...
}:

let
  name = "sync-shared-inputs";
in
{
  perSystem =
    { pkgs, system, ... }:
    let
      program = pkgs.writeShellApplication {
        inherit name;

        runtimeInputs = with pkgs; [ jq ];

        text = ''
          cd "$(git rev-parse --show-toplevel)"
          # `.#.` keeps Nix from trying `packages` and `legacyPackages` first.
          mapfile -t overrides < <(nix eval --json .#.apps.${system}.${name}.meta.overrideArgs | jq -r '.[]')
          nix flake lock ./flake/dev "''${overrides[@]}"
        '';
      };
    in
    {
      apps.${name} = {
        program = lib.getExe program;
        meta = {
          description = "Lock the dev partition's shared inputs to the main flake's";
          # Exposed so that the program evaluates it at run time, from the
          # working tree.
          overrideArgs = lib.concatLists (
            lib.mapAttrsToList (input: nodes: [
              "--override-input"
              input
              (lib.flakeRefToString nodes.main.locked)
            ]) config.sharedInputs
          );
        };
      };
    };
}
