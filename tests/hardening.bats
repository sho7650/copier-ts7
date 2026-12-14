#!/usr/bin/env bats

load test_helper

@test "generated pnpm settings disable the global virtual store and require mature releases" {
  generate

  grep -qxF 'enableGlobalVirtualStore: false' "${APP}/pnpm-workspace.yaml"
  grep -qxF 'minimumReleaseAgeStrict: true' "${APP}/pnpm-workspace.yaml"
  ! grep -qE '^(minimumReleaseAge|onlyBuiltDependencies):' "${APP}/pnpm-workspace.yaml"
}

@test "root and generated projects ignore env secrets but allow examples and direnv configuration" {
  generate
  git -C "${APP}" init -q

  local project path
  for project in "${REPO_ROOT}" "${APP}"; do
    for path in .env .env.local .env.production nested/.env nested/.env.local; do
      git -C "${project}" check-ignore --no-index -q "${path}"
    done
    for path in .env.example nested/.env.example .envrc; do
      run git -C "${project}" check-ignore --no-index -q "${path}"
      [ "${status}" -eq 1 ]
    done
  done
  git -C "${REPO_ROOT}" ls-files --error-unmatch .envrc
  [ -f "${APP}/.envrc" ]
}

@test "root and generated workflows pin every action and disable checkout credential persistence" {
  generate

  local workflow line count
  for workflow in "${REPO_ROOT}/.github/workflows/ci.yml" "${APP}/.github/workflows/ci.yml"; do
    count=0
    while IFS= read -r line; do
      [[ "${line}" =~ uses: ]] || continue
      [[ "${line}" =~ ^[[:space:]]*-[[:space:]]uses:[[:space:]][^[:space:]@]+@[0-9a-f]{40}[[:space:]]#[[:space:]]v[0-9]+\.[0-9]+\.[0-9]+$ ]]
      count=$((count + 1))
    done < "${workflow}"
    [ "${count}" -eq 2 ]
    grep -qxF '          persist-credentials: false' "${workflow}"
  done
  diff <(grep 'uses:' "${REPO_ROOT}/.github/workflows/ci.yml") \
    <(grep 'uses:' "${APP}/.github/workflows/ci.yml")
}

@test "root and generated Dependabot configurations update only GitHub Actions weekly" {
  generate

  local config
  for config in "${REPO_ROOT}/.github/dependabot.yml" "${APP}/.github/dependabot.yml"; do
    grep -qxF 'version: 2' "${config}"
    [ "$(grep -c 'package-ecosystem:' "${config}")" -eq 1 ]
    grep -qxF '  - package-ecosystem: "github-actions"' "${config}"
    grep -qxF '    directory: "/"' "${config}"
    grep -qxF '      interval: "weekly"' "${config}"
  done
}
