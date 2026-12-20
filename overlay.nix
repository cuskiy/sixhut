final: prev:
let
  lib = prev.lib;
  scanDir = (import ./lib.nix { inherit lib; }).scanDir;
  pkgPaths = scanDir ./pkgs "package.nix";
  overridePaths = scanDir ./overrides "override.nix";
  mine = lib.mapAttrs (_: v: final.callPackage v { }) pkgPaths;
  overridden = lib.mapAttrs (_: v: import v final prev) overridePaths;
  clash = builtins.intersectAttrs mine overridden;
  clashNames = builtins.attrNames clash;
in
assert lib.assertMsg (
  clashNames == [ ]
) "Duplicate packages: ${builtins.concatStringsSeq "," clashNames}";
mine // overridden
