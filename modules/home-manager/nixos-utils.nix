{
  lib,
  pkgs,
  ...
}:

let
  lib' = import ../../lib.nix {
    inherit lib;
    nixpkgs = pkgs.path;
  };
in
{
  meta.maintainers = with lib.maintainers; [ ilkecan ];

  # Home Manager has no equivalent of the NixOS `utils` module argument.
  _module.args.nixosUtils = lib'.nixosUtils;
}
