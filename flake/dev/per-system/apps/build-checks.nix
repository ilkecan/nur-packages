{
  lib,
  ...
}:

let
  name = "build-checks";

  substituters = [
    "https://ilkecan.cachix.org?priority=41"
    "https://nix-community.cachix.org?priority=42"
  ];
  trustedPublicKeys = [
    "ilkecan.cachix.org-1:hXb7Vo9EzaXiEb0elvG6Tt5TrP3zrcadyoX8c+lbeCY="
    "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  ];
  nixConfig = ''
    extra-substituters = ${lib.concatStringsSep " " substituters}
    extra-trusted-public-keys = ${lib.concatStringsSep " " trustedPublicKeys}
  '';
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
          # Append instead of replacing a `NIX_CONFIG` from the environment.
          export NIX_CONFIG="''${NIX_CONFIG:-}"$'\n'${lib.escapeShellArg nixConfig}

          # `--impure` is needed for `NIXPKGS_ALLOW_UNFREE=1`
          NIXPKGS_ALLOW_UNFREE=1 nix-fast-build --impure --no-nom --skip-cached --cachix-cache ilkecan "$@"
        '';
      };
    in
    {
      apps.${name} = {
        program = lib.getExe program;
        meta.description = "Build the checks with nix-fast-build and push them to cachix";
      };
    };
}
