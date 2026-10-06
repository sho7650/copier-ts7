#!/usr/bin/env bats
# Seam: `copier copy` → the generated files.

load test_helper

@test "package.json name is the project_name answer" {
  generate --data project_name=my-app

  [ "$(json_value package.json .name)" = "my-app" ]
}

@test "package.json description keeps quotes, backslashes and newlines" {
  local description=$'Say "hi" \\ to\nthe world'

  generate --data description="${description}"

  [ "$(json_value package.json .description)" = "${description}" ]
}

@test "LICENSE names author_name as the copyright holder for the current year" {
  generate --data author_name="Jane Doe"

  grep -qxF "Copyright (c) $(date +%Y) Jane Doe" "${APP}/LICENSE"
}

@test "package.json author is author_name, escaped as JSON" {
  generate --data author_name='Jane "JD" Doe'

  [ "$(json_value package.json .author)" = 'Jane "JD" Doe' ]
}

@test ".copier-answers.yml records the answers so updates do not ask again" {
  generate --data project_name=my-app --data description="An app" --data author_name="Jane Doe"

  local answers="${APP}/.copier-answers.yml"
  grep -qxF "project_name: my-app" "${answers}"
  grep -qxF "description: An app" "${answers}"
  grep -qxF "author_name: Jane Doe" "${answers}"
  grep -qxF "_src_path: ${TEMPLATE}" "${answers}"
}

@test "CLAUDE.md only imports the template conventions" {
  generate

  [ "$(cat "${APP}/CLAUDE.md")" = "@docs/template-claude.md" ]
  [ -s "${APP}/docs/template-claude.md" ]
}

@test "template decisions live in docs/template-decisions.md, leaving docs/decisions.md to the project" {
  generate

  grep -q "^## D1\\." "${APP}/docs/template-decisions.md"
  ! grep -q "^## D[0-9]" "${APP}/docs/decisions.md"
}

@test "README is titled with project_name and description and explains updating" {
  generate --data project_name=my-app --data description="An app"

  [ "$(sed -n 1p "${APP}/README.md")" = "# my-app" ]
  [ "$(sed -n 3p "${APP}/README.md")" = "An app" ]
  grep -qF "nix run .#update" "${APP}/README.md"
}

@test "the generated CI workflow passes actionlint" {
  generate

  actionlint "${APP}/.github/workflows/ci.yml"
}
