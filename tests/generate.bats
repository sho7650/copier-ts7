#!/usr/bin/env bats
# Seam: `copier copy` → the generated files.

load test_helper

@test "package.json name is the project_name answer" {
  generate --data project_name=my-app

  [ "$(json_value package.json .name)" = "my-app" ]
}
