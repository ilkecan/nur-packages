{
  lib,
}:

let
  inherit (lib)
    assertMsg
    attrNames
    concatMapStrings
    filterAttrs
    ;
in
{
  mkDrvAttrTrueCheck =
    {
      attr,
      name,
      packages,
      pkgs,
    }:
    let
      failing = attrNames (
        filterAttrs (
          pkgName: pkg:
          builtins.addErrorContext "while checking `${attr}` of package '${pkgName}'" (
            # `drvAttrs` excludes `passthru.<attr>`
            !pkg.drvAttrs.${attr} or false
          )
        ) packages
      );
    in
    pkgs.runCommand name { } (
      assert assertMsg (failing == [ ]) (
        concatMapStrings (pkgName: ''
          - Attribute `${pkgName}` has `${attr}` unset or set to `false`.
            Please enable `${attr} = true;` in packages/${pkgName}/package.nix.
        '') failing
      );
      ''
        touch $out
      ''
    );
}
