{
  description = "Inputs for the dev partition of ilkecan's NUR repository";

  inputs = {
    # Locked to the revision from the main flake.
    nixpkgs.url = "nixpkgs-unstable";

    git-hooks = {
      url = "git-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # Keep empty. Partitions expose their outputs through `partitionedAttrs`.
  outputs = _: { };
}
