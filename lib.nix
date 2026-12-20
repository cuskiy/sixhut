{ lib }:
{
  scanDir =
    dir: file:
    lib.mapAttrs (n: _: dir + /${n}/${file}) (
      lib.filterAttrs (_: v: v == "directory") (builtins.readDir dir)
    );
}
