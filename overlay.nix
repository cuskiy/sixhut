final: prev:
let
  inherit (import ./layout.nix prev.lib) lib scanned;
  mine = lib.mapAttrs (_: v: final.callPackage v { }) scanned.pkgs;
  overridden = lib.mapAttrs (_: v: import v final prev) scanned.overrides;
  clashNames = builtins.attrNames (builtins.intersectAttrs mine overridden);
in
assert lib.assertMsg (
  clashNames == [ ]
) "Duplicate packages: ${builtins.concatStringsSeq "," clashNames}";
mine // overridden
