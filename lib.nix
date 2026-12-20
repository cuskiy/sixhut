final: prev: {
  sixhut = {
    scanDir =
      dir: file:
      final.mapAttrs (n: _: dir + "/${n}/${file}") (
        final.filterAttrs (_: v: v == "directory") (builtins.readDir dir)
      );
  };
}
