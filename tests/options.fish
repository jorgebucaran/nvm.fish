source (status dirname)/fixtures/sandbox.fish

@echo Options

nvm install 20 >/dev/null
nvm install 22 >/dev/null

@test "use --silent suppresses standard output" -z "$(nvm use --silent 20)"
@test "use -s is short for --silent" -z "$(nvm use -s 22)"
@test "nvm --version displays the version" (nvm --version | string match --quiet -- "nvm, version *.*.*") $status -eq 0
@test "nvm -v is short for --version" "$(nvm -v)" = "$(nvm --version)"
@test "nvm --help displays the help" (nvm --help | string match --quiet -- "Usage: nvm *") $status -eq 0
@test "nvm -h is short for --help" "$(nvm -h)" = "$(nvm --help)"
@test "nvm without a command displays the help" "$(nvm)" = "$(nvm --help)"

nvm foo &>/dev/null
@test "nvm fails with an unknown command" $status -eq 1

nvm --silent &>/dev/null
@test "nvm --silent without a command fails" $status -eq 1

nvm --silent "" &>/dev/null
@test "nvm --silent with an empty command fails" $status -eq 1
