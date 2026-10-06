# Shared setup for the bats suites. Every test generates into its own temp dir.

REPO_ROOT="$(cd "$(dirname "${BATS_TEST_FILENAME}")/.." && pwd)"

# Generates a project from the working tree (HEAD plus uncommitted changes) into $APP.
# Extra arguments are passed to `copier copy`, e.g. --data project_name=foo.
generate() {
  APP="${BATS_TEST_TMPDIR}/app"
  copier copy --vcs-ref HEAD --defaults --quiet \
    --data author_name="Test Author" "$@" "${REPO_ROOT}" "${APP}"
}

# Prints the value at a jq path in a generated JSON file, e.g. json_value package.json .name
json_value() {
  jq -er "$2" "${APP}/$1"
}
