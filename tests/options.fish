source (status dirname)/fixtures/sandbox.fish

@echo Options

nvm install 20 >/dev/null
nvm install 22 >/dev/null

@test "use --silent prints nothing" -z "$(nvm use --silent 20)"
@test "use -s is short for --silent" -z "$(nvm use -s 22)"
@test "nvm --version prints the version of nvm" \
    (nvm --version | string match --quiet -- "nvm, version *.*.*") $status -eq 0
@test "nvm -v is short for --version" "$(nvm -v)" = "$(nvm --version)"
@test "nvm --help prints the usage" (nvm --help | string match --quiet -- "Usage: nvm *") $status -eq 0
@test "nvm -h is short for --help" "$(nvm -h)" = "$(nvm --help)"
@test "nvm without a command prints the usage" "$(nvm)" = "$(nvm --help)"

nvm foo &>/dev/null
@test "nvm fails with an unknown command" $status -eq 1
