# copier for the update app and for template development (docs/template-decisions.md D25).
# copier 9.14.0 to 9.18.x are affected by GHSA-g3fv-fhjg-54xh (git argument injection), and
# nixpkgs still ships 9.17.1. Builds 9.19.1 until nixpkgs catches up, then uses pkgs.copier.
pkgs:
let
  version = "9.19.1";
in
if pkgs.lib.versionAtLeast pkgs.copier.version "9.19.0" then
  pkgs.copier
else
  pkgs.copier.overridePythonAttrs (old: {
    inherit version;
    src = old.src.override {
      tag = "v${version}";
      hash = "sha256-ekxe6pnbbAf5Lp1MfZyhAYtQoMtQPaBdgNLjxs9DXm0=";
    };
    env = old.env // {
      POETRY_DYNAMIC_VERSIONING_BYPASS = version;
    };
  })
