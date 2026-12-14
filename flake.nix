{
  description = "copier-ts7 template development: copier, bats, actionlint and jq";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      # The same copier as the generated project's update app (docs/template-decisions.md D25).
      # Projects whose update app predates it run `nix run github:sho7650/copier-ts7#copier -- update`.
      packages = forAllSystems (pkgs: {
        copier = import ./template/nix/copier.nix pkgs;
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = [
            (import ./template/nix/copier.nix pkgs)
            pkgs.bats
            pkgs.actionlint
            pkgs.jq
            pkgs.git
          ];
        };
      });
    };
}
