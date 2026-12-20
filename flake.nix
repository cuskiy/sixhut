{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;
      scanDir = (import ./lib.nix { inherit lib; }).scanDir;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
      pkgsFor = system: nixpkgs.legacyPackages.${system};
      ownNames =
        builtins.attrNames (scanDir ./pkgs "package.nix") ++ builtins.attrNames (scanDir ./overrides "override.nix");
    in
    {
      overlays.default = import ./overlay.nix;
      packages = forAllSystems (
        system:
        let
          pkgsExtend = (pkgsFor system).extend self.overlays.default;
        in
        lib.getAttrs ownNames pkgsExtend
      );
      checks = self.packages;
      formatter = forAllSystems (
        system:
        let
          pkgs = (pkgsFor system);
        in
        pkgs.nixfmt-rs
      );
    };
}
