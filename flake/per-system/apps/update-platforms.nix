{
  config,
  lib,
  ...
}:

let
  name = "update-platforms";
in
{
  perSystem =
    { pkgs, system, ... }:
    let
      program = pkgs.writeShellApplication {
        inherit name;

        runtimeInputs = with pkgs; [ jq ];

        # Written only after the evaluation succeeds, so that a failed
        # evaluation leaves the file intact.
        text = ''
          cd "$(git rev-parse --show-toplevel)"
          # `.#.` skips Nix's search in `packages`, whose names come from the
          # file this writes, so it works even when that file is invalid.
          platforms=$(nix eval --json .#.apps.${system}.${name}.meta.byPackage | jq -S .)
          printf '%s\n' "$platforms" > flake/platforms.json
        '';
      };
    in
    {
      apps.${name} = {
        program = lib.getExe program;
        meta = {
          description = "Regenerate flake/platforms.json";
          # Exposed so that the program evaluates it at run time, from the
          # working tree. Per package, like the `meta.platforms` and
          # `meta.hydraPlatforms` it is derived from, even though its readers
          # look up one system at a time.
          inherit (config.platforms.evaluated) byPackage;
        };
      };
    };
}
