{
  description = "Inputs for the dev partition of ilkecan's NUR repository";

  inputs = {
    nixpkgs.url = "nixpkgs-unstable";

    git-hooks = {
      url = "git-hooks";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nur = {
      url = "nur";
      flake = false;
    };
  };

  # Keep empty. Partitions expose their outputs through `partitionedAttrs`.
  outputs = _: { };
}
