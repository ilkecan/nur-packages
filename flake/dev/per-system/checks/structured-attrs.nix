{
  lib',
  ...
}:

let
  name = "check-structured-attrs";
in
{
  perSystem =
    { config, pkgs, ... }:
    {
      # nixpkgs-vet requires `__structuredAttrs = true` of new packages
      # (NPV-166).
      checks.${name} = lib'._internal.mkDrvAttrTrueCheck {
        attr = "__structuredAttrs";
        inherit name pkgs;
        packages = config.packagePlatforms.available;
      };
    };
}
