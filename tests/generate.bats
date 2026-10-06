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
  grep -qxF "_src_path: ${REPO_ROOT}" "${answers}"
}
