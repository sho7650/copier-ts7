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
