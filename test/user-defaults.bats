bats_require_minimum_version 1.5.0

setup() {
  stubs="$BATS_TEST_TMPDIR/bin"
  store="$BATS_TEST_TMPDIR/store"
  mkdir -p "$stubs" "$store"
  cat >"$stubs/defaults" <<'EOF2'
#!/bin/sh
case $1 in
  write) printf '%s\n' "$5" >"$STORE/$2.$3"; echo "$*" >>"$STORE/calls" ;;
  read) [ -f "$STORE/$2.$3" ] && cat "$STORE/$2.$3" ;;
  delete) [ -f "$STORE/$2.$3" ] && rm "$STORE/$2.$3" ;;
esac
EOF2
  chmod +x "$stubs/defaults"
  export PATH="$stubs:$PATH" STORE="$store"
  list="$BATS_TEST_TMPDIR/defaults.tsv"
  printf 'NSGlobalDomain\tKeyRepeat\tfloat\t2\ncom.apple.dock\tautohide\tbool\ttrue\ncom.apple.finder\tFXPreferredViewStyle\tstring\tclmv\n' >"$list"
  user_defaults="$BATS_TEST_DIRNAME/../os/mac/user-defaults"
}

@test "apply writes each line with its type" {
  run "$user_defaults" apply "$list"
  [ "$status" -eq 0 ]
  grep -qx 'write NSGlobalDomain KeyRepeat -float 2' "$STORE/calls"
  grep -qx 'write com.apple.dock autohide -bool true' "$STORE/calls"
}

@test "check passes when the machine has every value, reading a bool as 1 and a float as a number" {
  echo 2.0 >"$STORE/NSGlobalDomain.KeyRepeat"
  echo 1 >"$STORE/com.apple.dock.autohide"
  echo clmv >"$STORE/com.apple.finder.FXPreferredViewStyle"
  run "$user_defaults" check "$list"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "check names each setting that differs or is not set" {
  echo 6 >"$STORE/NSGlobalDomain.KeyRepeat"
  echo clmv >"$STORE/com.apple.finder.FXPreferredViewStyle"
  run "$user_defaults" check "$list"
  [ "$status" -eq 1 ]
  [[ "$output" == *"NSGlobalDomain KeyRepeat: 6, want 2"* ]]
  [[ "$output" == *"com.apple.dock autohide: not set, want 1"* ]]
  [[ "$output" != *FXPreferredViewStyle* ]]
}

@test "delete removes each key and passes over one that is not set" {
  echo 2 >"$STORE/NSGlobalDomain.KeyRepeat"
  run "$user_defaults" delete "$list"
  [ "$status" -eq 0 ]
  [ ! -f "$STORE/NSGlobalDomain.KeyRepeat" ]
}

@test "an unknown mode is refused" {
  run "$user_defaults" reset "$list"
  [ "$status" -eq 2 ]
}
