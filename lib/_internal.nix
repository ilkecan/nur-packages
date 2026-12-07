{
  lib,
}:

let
  inherit (lib)
    assertMsg
    removePrefix
    ;
in
{
  gitRootRelativePath =
    { flake, option }:
    path:
    assert assertMsg (
      flake.outPath == flake.sourceInfo.outPath
    ) "`${option}` requires the flake to be at the root of its git repository.";
    removePrefix "${flake}/" (toString path);
}
