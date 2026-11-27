{
  config,
  lib,
  options,
  self,
  withSystem,
  ...
}:

let
  packageNames = lib.attrNames (lib.readDir "${self}/packages");
  recorded = lib.importJSON "${self}/flake/platforms.json";
in
{
  # The options are typed `raw` because only this module sets them, and type
  # checks would only slow down evaluation.
  options.platforms = {
    evaluated = {
      byPackage = lib.mkOption {
        type = lib.types.raw;
        internal = true;
        readOnly = true;
        description = ''
          For each package, the systems where it is available and the systems
          where CI builds it, as written to `flake/platforms.json`.
        '';
        example = {
          bitburner = {
            available = [
              "aarch64-linux"
              "x86_64-linux"
            ];
            build = [
              "aarch64-linux"
              "x86_64-linux"
            ];
          };
          fmodstudio = {
            available = [ "x86_64-linux" ];
            build = [ ];
          };
        };
      };

      bySystem = lib.mkOption {
        type = lib.types.raw;
        internal = true;
        readOnly = true;
        description = ''
          The same data as `evaluated.byPackage`, grouped by system.
        '';
        example = {
          x86_64-linux = {
            bitburner = {
              available = true;
              build = true;
            };
            fmodstudio = {
              available = true;
              build = false;
            };
          };
        };
      };
    };

    recorded.bySystem = lib.mkOption {
      type = lib.types.raw;
      internal = true;
      readOnly = true;
      description = ''
        The content of `flake/platforms.json`, grouped by system. Can be used
        without evaluating any package but might be stale.
      '';
      inherit (options.platforms.evaluated.bySystem) example;
    };
  };

  config.platforms = {
    evaluated = {
      byPackage =
        let
          inherit (config.platforms.evaluated) bySystem;
        in
        lib.genAttrs packageNames (name: {
          available = lib.filter (system: bySystem.${system}.${name}.available) config.systems;
          build = lib.filter (system: bySystem.${system}.${name}.build) config.systems;
        });

      bySystem = lib.genAttrs config.systems (
        system:
        withSystem system (
          { config, pkgs, ... }:
          lib.genAttrs packageNames (
            name:
            let
              package = config.legacyPackages.${name};
              # A platform instead of a bare system, so that platform patterns
              # in `meta` can match.
              available = lib.meta.availableOn pkgs.stdenv.hostPlatform package;
            in
            {
              inherit available;
              build = available && lib.elem system (package.meta.hydraPlatforms or [ system ]);
            }
          )
        )
      );
    };

    recorded.bySystem = lib.genAttrs config.systems (
      system:
      let
        isListed = lib.elem system;
      in
      lib.mapAttrs (_: entry: {
        available = isListed entry.available;
        build = isListed entry.build;
      }) recorded
    );
  };
}
