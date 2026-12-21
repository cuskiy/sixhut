final: prev:
let
  inherit (import ./layout.nix prev.lib) lib scanned;
  mine = lib.mapAttrs (_: v: final.callPackage v { }) scanned.pkgs;
  overridden = lib.mapAttrs (_: v: import v final prev) scanned.overrides;
  clashNames = builtins.attrNames (builtins.intersectAttrs scanned.pkgs scanned.overrides);
in
if clashNames != [ ] then
  throw "Duplicate packages in pkgs and overrides: ${builtins.concatStringsSep ", " clashNames}"
else
  mine // overridden
