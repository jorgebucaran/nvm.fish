source (status dirname)/fixtures/sandbox.fish

nvm install --silent 20
nvm install --silent 22

@test "use --silent suppresses standard output" -z "$(nvm use --silent 20)"

nvm &>/dev/null
@test "nvm exits with status 2 without a command" $status -eq 2

nvm foo &>/dev/null
@test "nvm exits with status 2 on an unknown command" $status -eq 2

nvm --silent &>/dev/null
@test "nvm --silent exits with status 2 without a command" $status -eq 2
