# Shared setup for the bats suites. Every test generates into its own temp dir.

REPO_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

# Commits the working tree (tracked and untracked, minus ignored files) into a clone at
# $TEMPLATE, so the generated project records a commit that exists and can be updated from.
snapshot_template() {
  TEMPLATE="${BATS_TEST_TMPDIR}/template"
  git clone -q "${REPO_ROOT}" "${TEMPLATE}"
  (cd "${REPO_ROOT}" && git ls-files -z --cached --others --exclude-standard |
    xargs -0 tar -cf - 2>/dev/null) | tar -xf - -C "${TEMPLATE}"
  (cd "${REPO_ROOT}" && git ls-files -z --deleted) | (cd "${TEMPLATE}" && xargs -0 rm -f)
  git -C "${TEMPLATE}" add -A
  git -C "${TEMPLATE}" -c user.name=Test -c user.email=test@example.com \
    commit -q --allow-empty -m "test: working tree snapshot"
}

# Generates a project from a snapshot of the working tree into $APP.
# Extra arguments are passed to `copier copy`, e.g. --data project_name=foo.
generate() {
  snapshot_template
  APP="${BATS_TEST_TMPDIR}/app"
  copier copy --vcs-ref HEAD --defaults --quiet \
    --data author_name="Test Author" "$@" "${TEMPLATE}" "${APP}"
}

# Prints the value at a jq path in a generated JSON file, e.g. json_value package.json .name
json_value() {
  jq -er "$2" "${APP}/$1"
}
