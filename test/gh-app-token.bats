bats_require_minimum_version 1.5.0

setup() {
  stubs="$BATS_TEST_TMPDIR/bin"
  mkdir -p "$stubs"
  openssl genrsa -out "$BATS_TEST_TMPDIR/key.pem" 2048 2>/dev/null
  printf '#!/bin/sh\ntouch "%s/curl-ran"\nprintf %s\n' "$BATS_TEST_TMPDIR" "'{\"token\":\"x\"}\n201'" >"$stubs/curl"
  chmod +x "$stubs/curl"
}

@test "a jq that cannot run is reported as such, before the request" {
  printf '#!/bin/sh\nexit 127\n' >"$stubs/jq"
  chmod +x "$stubs/jq"
  run env PATH="$stubs:$PATH" "$BATS_TEST_DIRNAME/../bin/gh-app-token" 1 2 "$BATS_TEST_TMPDIR/key.pem"
  [ "$status" -ne 0 ]
  [[ "$output" == *"gh-app-token: cannot run jq"* ]]
  [ ! -e "$BATS_TEST_TMPDIR/curl-ran" ]
}

@test "the token is printed on stdout" {
  run --separate-stderr env PATH="$stubs:$PATH" "$BATS_TEST_DIRNAME/../bin/gh-app-token" 1 2 "$BATS_TEST_TMPDIR/key.pem"
  [ "$status" -eq 0 ]
  [ "$output" = x ]
}
