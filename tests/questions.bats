#!/usr/bin/env bats
# Seam: `copier copy` with invalid answers → rejected by the question validator,
# valid ones → accepted.

load test_helper

# Fails unless `generate` with the given arguments is rejected by the validator of $1.
assert_rejected() {
  local question="$1"
  shift
  run generate "$@"
  [ "${status}" -ne 0 ] && [[ "${output}" == *"Validation error for question '${question}'"* ]] ||
    { echo "not rejected by ${question} validator: $*"; return 1; }
}

@test "project_name rejects names that npm does not accept" {
  local too_long
  too_long="$(printf 'a%.0s' $(seq 215))"

  for name in Invalid_Name .hidden _private node_modules favicon.ico "has space" "${too_long}" \
    $'my-app\n' $'my-app\nother'; do
    assert_rejected project_name --data project_name="${name}"
  done
}

@test "project_name rejects Node.js core module names" {
  for name in http fs path stream; do
    assert_rejected project_name --data project_name="${name}"
  done
}

@test "project_name accepts scoped names, including a core module name under a scope" {
  generate --data project_name=@scope/http

  [ "$(json_value package.json .name)" = "@scope/http" ]
}

@test "author_name rejects an empty or blank answer" {
  for author in "" "   "; do
    assert_rejected author_name --data author_name="${author}"
  done
}

@test "description rejects line breaks and control characters" {
  # The last two are U+0085 (a C1 control) and U+2028 (LINE SEPARATOR), written as UTF-8 bytes.
  for description in $'two\nlines' $'carriage\rreturn' $'tab\there' $'escape\e[31m' \
    $'next\xc2\x85line' $'line\xe2\x80\xa8separator'; do
    assert_rejected description --data description="${description}"
  done
}

@test "author_name rejects line breaks and control characters" {
  for author in $'Jane Doe\n' $'Jane\nDoe' $'Jane\rDoe' $'Jane\tDoe' $'Jane\xc2\x85Doe' \
    $'Jane\xe2\x80\xa9Doe'; do
    assert_rejected author_name --data author_name="${author}"
  done
}

@test "author_name and description accept letters outside ASCII" {
  generate --data author_name="José Müller" --data description="日本語の説明"

  [ "$(json_value package.json .author)" = "José Müller" ]
  [ "$(json_value package.json .description)" = "日本語の説明" ]
}
