{
  lib,
}:

let
  inherit (lib)
    assertMsg
    mapAttrs
    mkDefault
    optionalAttrs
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

  mkSyncGitHook =
    {
      appName,
      config,
      description,
      files,
      includeDeleted ? false,
    }:
    mapAttrs (_: mkDefault) {
      enable = true;
      inherit description files;
      entry = config.apps.${appName}.program;
      pass_filenames = false;
    }
    // optionalAttrs includeDeleted {
      # git-hooks.nix also defines `raw`. Its definition would replace this one
      # if `mkDefault` wrapped all of `raw`.
      raw.include_deleted = mkDefault true;
    }
    # a967d66 (2026-11-25) added `formatterConfigFile` and the hooks'
    # `formatter` option to git-hooks.nix.
    // optionalAttrs (config.pre-commit.settings or { } ? formatterConfigFile) {
      formatter = mkDefault false;
    };
}
