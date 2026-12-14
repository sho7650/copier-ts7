#!/usr/bin/env bats
# Seam: the generated project's own commands, run as its README describes.
# Slow: downloads Node.js, pnpm and the npm dependencies.

load test_helper

# Follows the README: install (creating the lockfile), then the initial commit.
setup() {
  generate --data project_name=my-app
  git -C "${APP}" init -q -b main
  git -C "${APP}" add -A
  in_app pnpm install
  git -C "${APP}" add -A
  git -C "${APP}" -c user.name=Test -c user.email=test@example.com \
    commit -q -m "chore: initial commit from copier-ts7"
}

# Runs a command inside the generated project's dev shell.
in_app() {
  (cd "${APP}" && nix develop --command "$@")
}

@test "the generated project passes nix flake check and pnpm run check" {
  (cd "${APP}" && nix flake check)
  in_app pnpm run check
}

@test "nix run .#update reuses the recorded answers without asking" {
  # The project was generated from the snapshot's HEAD, which sorts above the
  # latest tag. Without --vcs-ref HEAD, copier would update to that tag and
  # refuse the downgrade.
  run bash -c 'cd "$1" && nix run .#update -- --vcs-ref HEAD </dev/null' _ "${APP}"

  [ "${status}" -eq 0 ] || { echo "${output}"; return 1; }
}

@test "nix run .#update runs a copier not affected by GHSA-g3fv-fhjg-54xh" {
  run bash -c 'cd "$1" && nix run .#update -- --version' _ "${APP}"

  [ "${status}" -eq 0 ] || { echo "${output}"; return 1; }
  assert_patched_copier "${lines[-1]}"
}
