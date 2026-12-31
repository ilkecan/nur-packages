# Don't merge this into `packages.nix`. `overlay.nix` imports that file too, so
# an entry here would replace the nixpkgs package of the same name.
{
  zellij-autolock = throw "`zellij-autolock` has been removed because Nixpkgs has included it since version 26.11. Replace `\${pkgs.nur.repos.ilkecan.zellij-autolock}/share/zellij/plugins/zellij-autolock.wasm` with `\${pkgs.zellijPlugins.autolock}`.";
  zellij-workspace = throw "`zellij-workspace` has been removed because Nixpkgs has included it since version 26.11. Replace `\${pkgs.nur.repos.ilkecan.zellij-workspace}/share/zellij/plugins/zellij-workspace.wasm` with `\${pkgs.zellijPlugins.workspace}`.";
}
