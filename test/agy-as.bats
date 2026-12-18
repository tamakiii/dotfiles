bats_require_minimum_version 1.5.0

setup() {
  stubs="$BATS_TEST_TMPDIR/bin"
  mkdir -p "$stubs"
  cat >"$stubs/agy" <<'EOF'
#!/bin/sh
echo "$HOME|$*" >>"$CALLS"
case "$*" in
  "login --status")
    [ -f "$HOME/signed-in" ] || { echo "Error: not signed in; run 'agy login' to sign in" >&2; exit 1; }
    echo "Signed in as $(cat "$HOME/signed-in")${STATUS_SUFFIX- (Google OAuth).}"
    ;;
  login)
    echo "$LOGIN_AS" >"$HOME/signed-in"
    ;;
esac
EOF
  chmod +x "$stubs/agy"
  export PATH="$stubs:$PATH"
  export CALLS="$BATS_TEST_TMPDIR/calls"
  export HOME="$BATS_TEST_TMPDIR/home"
  export XDG_CONFIG_HOME="$BATS_TEST_TMPDIR/config"
  export XDG_DATA_HOME="$BATS_TEST_TMPDIR/data"
  mkdir -p "$HOME" "$XDG_CONFIG_HOME/agy-as"
  cat >"$XDG_CONFIG_HOME/agy-as/identities" <<'EOF'
# identity  email  [own-home]
work      work@example.com
personal  personal@example.com  own-home
EOF
  agy_as="$BATS_TEST_DIRNAME/../os/mac/bin/agy-as"
}

@test "an identity without own-home runs agy with the caller's HOME and arguments" {
  echo work@example.com >"$HOME/signed-in"
  run "$agy_as" work -p "hello world"
  [ "$status" -eq 0 ]
  [ "$(tail -n 1 "$CALLS")" = "$HOME|-p hello world" ]
}

@test "an own-home identity runs agy with HOME under XDG_DATA_HOME" {
  own="$XDG_DATA_HOME/agy-as/personal"
  mkdir -p "$own"
  echo personal@example.com >"$own/signed-in"
  run "$agy_as" personal models
  [ "$status" -eq 0 ]
  [ "$(tail -n 1 "$CALLS")" = "$own|models" ]
}

@test "agy is not run when its HOME is signed in as another account" {
  echo personal@example.com >"$HOME/signed-in"
  run "$agy_as" work -p hi
  [ "$status" -ne 0 ]
  [[ "$output" == *"signed in as personal@example.com, not work@example.com"* ]]
  ! grep -q -- '-p hi' "$CALLS"
}

@test "an identity that is not signed in is told how to sign in" {
  run "$agy_as" personal -p hi
  [ "$status" -ne 0 ]
  [[ "$output" == *"run: agy-as personal login"* ]]
  ! grep -q -- '-p hi' "$CALLS"
}

@test "login creates the identity's HOME, readable by the owner alone, and signs in there" {
  LOGIN_AS=personal@example.com run "$agy_as" personal login
  [ "$status" -eq 0 ]
  own="$XDG_DATA_HOME/agy-as/personal"
  [ "$(stat -f %Lp "$own" 2>/dev/null || stat -c %a "$own")" = 700 ]
  [ "$(cat "$XDG_DATA_HOME/agy-as/personal/signed-in")" = personal@example.com ]
  [ ! -e "$HOME/signed-in" ]
}

@test "login as the wrong account fails and says which account to choose in the browser" {
  LOGIN_AS=work@example.com run "$agy_as" personal login
  [ "$status" -ne 0 ]
  [[ "$output" == *"not personal@example.com"* ]]
  [[ "$output" == *"choose personal@example.com in the browser"* ]]
}

@test "an unknown identity lists the configured ones" {
  run "$agy_as" nobody
  [ "$status" -ne 0 ]
  [[ "$output" == *"unknown identity: nobody"* ]]
  [[ "$output" == *"  work"* ]]
  [[ "$output" == *"  personal"* ]]
}

@test "an identity that could name a path outside the data directory is refused" {
  run "$agy_as" ../work
  [ "$status" -ne 0 ]
  [[ "$output" == *"invalid identity"* ]]
  run "$agy_as" ..
  [ "$status" -ne 0 ]
  [[ "$output" == *"invalid identity"* ]]
}

@test "a status line without the sign-in method still names the account" {
  echo work@example.com >"$HOME/signed-in"
  STATUS_SUFFIX=. run "$agy_as" work models
  [ "$status" -eq 0 ]
  [ "$(tail -n 1 "$CALLS")" = "$HOME|models" ]
}

@test "agy missing from PATH is reported as such, not as a missing sign-in" {
  PATH=/usr/bin:/bin run "$agy_as" work models
  [ "$status" -ne 0 ]
  [[ "$output" == *"agy is not on PATH"* ]]
}
