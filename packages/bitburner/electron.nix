{
  src,
  version,

  buildNpmPackage,
}:

buildNpmPackage (_finalAttrs: {
  pname = "bitburner-electron";
  inherit version;

  src = src + "/electron";
  npmDepsHash = "sha256-YUeDgOydk5hISNdlanfec7KfUxSQB4czeNE3PBMVKCk=";

  __structuredAttrs = true;

  dontNpmBuild = true;

  installPhase = ''
    mkdir $out
    cp -r . $out
  '';
})
