{
  lib,
  ...
}:

let
  name = "ci";
in
{
  perSystem =
    { pkgs, ... }:
    let
      program = pkgs.writeShellApplication {
        inherit name;

        runtimeInputs = with pkgs; [
          cachix
          nix-fast-build
        ];

        text = ''
          # `--impure` is needed for `NIXPKGS_ALLOW_UNFREE=1`
          NIXPKGS_ALLOW_UNFREE=1 nix-fast-build --impure --no-nom --skip-cached --cachix-cache ilkecan "$@"
        '';
      };
    in
    {
      apps.${name} = {
        program = lib.getExe program;
        meta.description = "CI check using nix-fast-build";
      };
    };
}
