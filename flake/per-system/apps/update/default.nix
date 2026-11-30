{
  inputs,
  lib,
  ...
}:

{
  perSystem =
    { pkgs, ... }:
    let
      program = pkgs.writeShellApplication {
        name = "update";

        runtimeInputs = with pkgs; [
          git
          python3
        ];

        text = ''
          # Update scripts evaluate the `default.nix` of the current directory.
          cd "$(git rev-parse --show-toplevel)"

          # Pin `<nixpkgs>` for `packages-json.nix`, `shell.nix` and the
          # `default.nix` that update scripts evaluate.
          export NIX_PATH=nixpkgs=${inputs.nixpkgs}

          packages_json=$(nix-build --no-out-link ${./packages-json.nix} --argstr root "$PWD" --argstr attrs "$*")

          # With `--keep-going`, `update.py` exits 0 even if updates fail.
          # Failed ones leave `<pname>.log` files in the root. These are
          # deliberately not gitignored so that they show up as untracked.
          python3 ${inputs.nixpkgs}/maintainers/scripts/update.py "$packages_json" --keep-going
        '';
      };
    in
    {
      apps.update = {
        program = lib.getExe program;
        meta.description = "Run the update scripts of this repository's packages";
      };
    };
}
