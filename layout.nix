baseLib:
let
  lib = baseLib.extend (import ./lib.nix);
in
{
  inherit lib;
  scanned = {
    pkgs = lib.sixhut.scanDir ./pkgs "package.nix";
    overrides = lib.sixhut.scanDir ./overrides "override.nix";
  };
}
