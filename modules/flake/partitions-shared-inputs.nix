{
  config,
  flake-parts-lib,
  inputs,
  lib,
  self,
  ...
}:

let
  name = "partitions-shared-inputs";
  appName = "sync-${name}";
  checkName = "check-${name}";
  description = "Lock the inputs that partitions share with the main flake to the main flake's revisions";

  enabledPartitions = lib.filterAttrs (_: partition: partition.sharedInputs.enable) config.partitions;
  enabled = enabledPartitions != { };

  # The partition's flake directory, relative to the main flake's root.
  directory =
    name: partition:
    # The app and the hook assume that the main flake is at the root of the git
    # repository.
    assert lib.assertMsg (self.outPath == self.sourceInfo.outPath)
      "`partitions.${name}.sharedInputs.enable` requires the main flake to be at the root of its git repository.";
    assert lib.assertMsg (lib.isPath partition.extraInputsFlake)
      "`partitions.${name}.sharedInputs.enable` requires `partitions.${name}.extraInputsFlake` to be a path.";
    lib.removePrefix "${self}/" (toString partition.extraInputsFlake);

  rootInputs =
    file:
    let
      lock = lib.importJSON file;
      # An input declared with `follows` is locked as the path of input names
      # that leads to its node from the root.
      resolve =
        ref:
        if lib.isList ref then
          lib.foldl' (node: name: resolve lock.nodes.${node}.inputs.${name}) lock.root ref
        else
          ref;
    in
    lib.mapAttrs (_: ref: {
      node = lock.nodes.${resolve ref};
      follows = lib.isList ref;
    }) lock.nodes.${lock.root}.inputs;

  mainLock = rootInputs "${self}/flake.lock";

  partitionSubmodule =
    { config, name, ... }:
    {
      options.sharedInputs = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = ''
            Whether the partition uses the main flake's inputs in place of the inputs of the same name from `extraInputsFlake`.
            Inputs that `extraInputsFlake` declares with `follows` are excluded.
            `extraInputsFlake` must be a path.
            The main flake must be at the root of its git repository.

            This also adds the app `${appName}` and the check `${checkName}`.
            The app locks the shared inputs of every enabled partition to the main flake's revisions.
            The check fails while they differ.
          '';
        };

        inputs = lib.mkOption {
          # `raw` because only this module sets it, and type checks would only
          # slow down evaluation.
          type = lib.types.raw;
          internal = true;
          readOnly = true;
          description = ''
            The shared inputs, each with its lock nodes in the main flake (`main`) and in `extraInputsFlake` (`partition`).
          '';
        };
      };

      config = lib.mkIf config.sharedInputs.enable {
        sharedInputs.inputs =
          let
            # Inputs that the partition declares with `follows` are left out,
            # because they don't add a revision of their own.
            partitionLock = lib.filterAttrs (_: input: !input.follows) (
              rootInputs "${self}/${directory name config}/flake.lock"
            );
          in
          lib.mapAttrs (name: input: {
            main = input.node;
            partition = partitionLock.${name}.node;
          }) (lib.intersectAttrs partitionLock mainLock);

        # The partition uses the main flake's copies of the shared inputs, so
        # that both evaluations see the same values. For example,
        # `--override-input` also reaches the partition's `inputs`, and outputs
        # of these inputs that both sides use are evaluated once.
        #
        # `mkForce` because flake-parts defines `extraInputs` from
        # `extraInputsFlake` at normal priority.
        extraInputs = lib.mapAttrs (name: _: lib.mkForce inputs.${name}) config.sharedInputs.inputs;
      };
    };

  program =
    pkgs: system:
    pkgs.writeShellApplication {
      name = appName;

      runtimeInputs = with pkgs; [ jq ];

      text = ''
        cd "$(git rev-parse --show-toplevel)"
        # `#.` keeps Nix from trying `packages` and `legacyPackages` first.
        lockArgs=$(nix eval --json .#.apps.${system}.${appName}.meta.lockArgs)
        while read -r partitionArgs; do
          mapfile -t args < <(jq -r '.[]' <<<"$partitionArgs")
          nix flake lock "''${args[@]}"
        done < <(jq -c '.[]' <<<"$lockArgs")
      '';
    };

  appPerSystem =
    { pkgs, system, ... }:
    {
      apps.${appName} = {
        program = lib.getExe (program pkgs system);
        meta = {
          inherit description;
          # Exposed so that the program evaluates it at run time.
          lockArgs = lib.mapAttrs (
            name: partition:
            [ "./${directory name partition}" ]
            ++ lib.concatLists (
              lib.mapAttrsToList (inputName: input: [
                "--override-input"
                inputName
                (lib.flakeRefToString input.main.locked)
              ]) partition.sharedInputs.inputs
            )
          ) enabledPartitions;
        };
      };
    };

  checkPerSystem =
    { pkgs, ... }:
    let
      differing = lib.concatLists (
        lib.mapAttrsToList (
          name: partition:
          let
            names = lib.attrNames (
              lib.filterAttrs (
                _: input: input.main.locked != input.partition.locked
              ) partition.sharedInputs.inputs
            );
          in
          lib.optional (names != [ ])
            "`flake.lock` and `${directory name partition}/flake.lock` lock these inputs differently: ${lib.concatStringsSep ", " names}."
        ) enabledPartitions
      );
    in
    {
      checks.${checkName} = pkgs.runCommand checkName { } (
        assert lib.assertMsg (differing == [ ]) ''
          ${lib.concatLines differing}Run `nix run .#${appName}`.
        '';
        ''
          touch $out
        ''
      );
    };

  gitHookPerSystem =
    { config, ... }:
    {
      sharedInputs.gitHook =
        lib.mapAttrs (_: lib.mkDefault) {
          enable = true;
          inherit description;
          entry = config.apps.${appName}.program;
          pass_filenames = false;
          files = "^(${
            lib.concatMapStringsSep "|" lib.escapeRegex (
              [ "flake.lock" ]
              ++ lib.concatLists (
                lib.mapAttrsToList (name: partition: [
                  "${directory name partition}/flake.nix"
                  "${directory name partition}/flake.lock"
                ]) enabledPartitions
              )
            )
          })$";
        }
        # a967d66 (2026-11-25) added `formatterConfigFile` and the hooks'
        # `formatter` option to git-hooks.nix.
        // lib.optionalAttrs (config.pre-commit.settings or { } ? formatterConfigFile) {
          formatter = lib.mkDefault false;
        };
    };
in
{
  options = {
    partitions = lib.mkOption {
      type = lib.types.attrsOf (lib.types.submodule partitionSubmodule);
    };

    perSystem = flake-parts-lib.mkPerSystemOption {
      options.sharedInputs.gitHook = lib.mkOption {
        # `attrsOf` would resolve each attribute as its own option value, which
        # removes its `mkDefault`. Use `raw` to keep `mkDefault` for the hook's
        # options.
        type = lib.types.raw;
        readOnly = true;
        description = ''
          A git-hooks.nix hook that runs the app `${appName}`.
          Defined in every evaluation, including the partitions', if any partition enables `sharedInputs`.
          Use it where git-hooks.nix is imported, for example as `pre-commit.settings.hooks.${name} = config.sharedInputs.gitHook`.
        '';
      };
    };
  };

  # flake-parts evaluates each partition with the main flake's modules. So
  # these also reach the partitions that `partitionedAttrs` routes outputs to.
  config.perSystem = lib.mkIf enabled {
    imports = [
      appPerSystem
      checkPerSystem
      gitHookPerSystem
    ];
  };
}
