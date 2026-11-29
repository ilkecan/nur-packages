{
  src,
  version,

  buildNpmPackage,
}:

buildNpmPackage (_finalAttrs: {
  pname = "bitburner-electron";
  inherit version;

  src = src + "/electron";
  npmDepsHash = "sha256-esWF/kNXcs2BVXsHvlnQRv9CACf+/UBs79A03EV7Zps=";

  __structuredAttrs = true;

  dontNpmBuild = true;

  installPhase = ''
    mkdir $out
    cp -r . $out
  '';
})
