{
  pkgs,
  system,
}:

pkgs.writeShellApplication {
  name = "update-platforms";

  runtimeInputs = with pkgs; [ jq ];

  # Written only after the evaluation succeeds, so that a failed evaluation
  # leaves the file intact.
  text = ''
    cd "$(git rev-parse --show-toplevel)"
    platforms=$(nix eval --json .#apps.${system}.update-platforms.meta.byPackage | jq -S .)
    printf '%s\n' "$platforms" > flake/platforms.json
  '';
}
