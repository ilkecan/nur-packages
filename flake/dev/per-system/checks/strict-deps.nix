{
  lib',
  ...
}:

let
  name = "check-strict-deps";
in
{
  perSystem =
    { config, pkgs, ... }:
    {
      # nixpkgs-vet requires `strictDeps = true` of new packages (NPV-164).
      checks.${name} = lib'._internal.mkDrvAttrTrueCheck {
        attr = "strictDeps";
        inherit name pkgs;
        packages = config.packagePlatforms.available;
      };
    };
}
