#!/usr/bin/env bats

setup() {
  root=$BATS_TEST_TMPDIR/dotfiles
  plugin=$BATS_TEST_TMPDIR/plugins/example
  upstream=$BATS_TEST_TMPDIR/upstream/octo-org/example
  mkdir -p "$root/tools" "$upstream"
  cp "$BATS_TEST_DIRNAME/../tools/checkout-flake-input" "$root/tools/"

  export GIT_CONFIG_GLOBAL=$BATS_TEST_TMPDIR/gitconfig GIT_CONFIG_NOSYSTEM=1
  git config --global user.name test
  git config --global user.email test@example.com
  git config --global "url.$BATS_TEST_TMPDIR/upstream/.insteadOf" https://github.com/

  git init -q "$upstream"
  git -C "$upstream" config uploadpack.allowAnySHA1InWant true
  old=$(commit old)
  new=$(commit new)
  pin "$old"
}

commit() {
  echo "$1" > "$upstream/example.zsh"
  git -C "$upstream" add example.zsh
  git -C "$upstream" commit -q -m "$1"
  git -C "$upstream" rev-parse HEAD
}

pin() {
  cat > "$root/flake.lock" <<LOCK
{"root": "root", "nodes": {
  "root": {"inputs": {"example": "example"}},
  "example": {"locked": {"type": "github", "owner": "octo-org", "repo": "example", "rev": "$1"}}}}
LOCK
}

checkout() { "$root/tools/checkout-flake-input" "$@"; }

@test "a missing checkout is made at the pinned commit" {
  checkout example "$plugin"
  [ "$(git -C "$plugin" rev-parse HEAD)" = "$old" ]
  [ "$(cat "$plugin/example.zsh")" = old ]
  checkout --check example "$plugin"
}

@test "an existing clone moves to the pinned commit, forward and back" {
  git clone -q "$upstream" "$plugin"
  checkout example "$plugin"
  [ "$(git -C "$plugin" rev-parse HEAD)" = "$old" ]
  pin "$new"
  run checkout --check example "$plugin"
  [ "$status" = 1 ]
  checkout example "$plugin"
  [ "$(cat "$plugin/example.zsh")" = new ]
}

@test "edited files are reported and kept, at the pinned commit and behind it" {
  checkout example "$plugin"
  echo mine > "$plugin/example.zsh"
  for rev in "$old" "$new"; do
    pin "$rev"
    run checkout example "$plugin"
    [ "$status" = 1 ]
    [[ $output == *"has edited files"* ]]
    run checkout --check example "$plugin"
    [ "$status" = 1 ]
  done
  [ "$(cat "$plugin/example.zsh")" = mine ]
}

@test "a file that git does not track does not stop a move" {
  checkout example "$plugin"
  touch "$plugin/.DS_Store"
  pin "$new"
  checkout example "$plugin"
  [ "$(cat "$plugin/example.zsh")" = new ]
}

@test "a commit that cannot be fetched leaves nothing behind" {
  pin 0123456789012345678901234567890123456789
  run checkout example "$plugin"
  [ "$status" != 0 ]
  [ -z "$(ls "$BATS_TEST_TMPDIR/plugins")" ]
}

@test "an input that flake.lock does not pin is an error" {
  run checkout other "$plugin"
  [ "$status" = 1 ]
  [[ $output == *"pins no GitHub input named other"* ]]
}
