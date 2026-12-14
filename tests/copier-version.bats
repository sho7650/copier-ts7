#!/usr/bin/env bats
# Seam: the copier that template development and copier itself use.

load test_helper

@test "the dev shell's copier is not affected by GHSA-g3fv-fhjg-54xh" {
  assert_patched_copier "$(copier --version)"
}

@test "copier.yml refuses copier releases affected by GHSA-g3fv-fhjg-54xh" {
  grep -qxF "_min_copier_version: \"${PATCHED_COPIER}\"" "${REPO_ROOT}/copier.yml"
}

# Projects generated before v0.2.0 have an update app with an affected copier, which
# _min_copier_version now refuses; they update once with this one instead.
@test "the template flake provides the patched copier for projects generated earlier" {
  run nix run "${REPO_ROOT}#copier" -- --version

  [ "${status}" -eq 0 ] || { echo "${output}"; return 1; }
  assert_patched_copier "${lines[-1]}"
}

@test "a project generated from v0.1.0 updates to HEAD with the patched copier" {
  snapshot_template
  APP="${BATS_TEST_TMPDIR}/app"
  copier copy --vcs-ref v0.1.0 --defaults --quiet --data author_name="Test Author" "${TEMPLATE}" "${APP}"
  git -C "${APP}" init -q -b main
  git -C "${APP}" add -A
  git -C "${APP}" -c user.name=Test -c user.email=test@example.com commit -q -m "chore: initial commit"

  run bash -c 'cd "$1" && copier update --vcs-ref HEAD --defaults --quiet' _ "${APP}"

  [ "${status}" -eq 0 ] || { echo "${output}"; return 1; }
  ! grep -rlE '^(<<<<<<<|>>>>>>>)' "${APP}"

  # As README says: commit the migration, after which the project's own update app works.
  git -C "${APP}" add -A
  git -C "${APP}" -c user.name=Test -c user.email=test@example.com commit -q -m "chore: update from copier-ts7"
  run bash -c 'cd "$1" && nix run .#update -- --version' _ "${APP}"
  [ "${status}" -eq 0 ] || { echo "${output}"; return 1; }
  assert_patched_copier "${lines[-1]}"
}
