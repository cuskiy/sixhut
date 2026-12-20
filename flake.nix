{
  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  outputs =
    { self, nixpkgs }:
    let
      inherit (import ./layout.nix nixpkgs.lib) lib scanned;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
      ownNames = builtins.attrNames scanned.pkgs ++ builtins.attrNames scanned.overrides;

      basePkgs = forAllSystems (system: nixpkgs.legacyPackages.${system});
      pkgsBySystem = forAllSystems (
        system: nixpkgs.legacyPackages.${system}.extend self.overlays.default
      );
    in
    {
      overlays.default = import ./overlay.nix;
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsBySystem.${system};
        in
        lib.filterAttrs (_: pkgs: lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs) (
          lib.getAttrs ownNames pkgs
        )
      );
      checks = self.packages;
      formatter = forAllSystems (system: basePkgs.${system}.nixfmt-rs);
    };
}
