{
  description = "susky's nix packages hut";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
  };

  outputs =
    { nixpkgs, self }:
    let
      inherit (import ./layout.nix nixpkgs.lib) lib scanned;
      systems = [
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = lib.genAttrs systems;
      ownNames = builtins.attrNames scanned.pkgs ++ builtins.attrNames scanned.overrides;

      basePkgs = forAllSystems (system: nixpkgs.legacyPackages.${system});
      pkgsBySystem = forAllSystems (system: basePkgs.${system}.extend self.overlays.default);
    in
    {
      overlays.default = import ./overlay.nix;
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsBySystem.${system};
        in
        lib.filterAttrs (_: v: lib.meta.availableOn v.stdenv.hostPlatform v) (lib.getAttrs ownNames pkgs)
      );
      checks = self.packages;
      formatter = forAllSystems (system: basePkgs.${system}.nixfmt-rs);
      apps = forAllSystems (
        system:
        let
          pkgs = pkgsBySystem.${system};
          updates = lib.filterAttrs (_: drv: drv ? passthru.updateScript) (
            lib.getAttrs (builtins.attrNames scanned.pkgs) pkgs
          );
        in
        {
          update = {
            type = "app";
            program = lib.getExe (
              pkgs.writeShellApplication {
                name = "update";
                runtimeInputs = [
                  pkgs.nix-update
                  pkgs.git
                ];
                text = ''
                  cd "$(git rev-parse --show-toplevel)"
                  names=(${lib.escapeShellArgs (builtins.attrNames updates)})
                  failed=()
                  for p in "''${names[@]}"; do
                    nix-update --flake "$p" || failed+=("$p")
                  done
                  if [ "''${#failed[@]}" -ne 0 ]; then
                    echo "failed: ''${failed[*]}" >&2
                    exit 1
                  fi
                '';
              }
            );
          };
        }
      );
    };
}
