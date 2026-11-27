{
  config,
  lib,
  ...
}:

let
  inherit (config) platforms;
in
{
  perSystem =
    { config, system, ... }:
    let
      # Names from `flake/platforms.json`, because filtering by `meta` would
      # evaluate every package.
      available = lib.filterAttrs (_: entry: entry.available) platforms.recorded.bySystem.${system};
    in
    {
      packages = lib.intersectAttrs available config.legacyPackages;
    };
}
