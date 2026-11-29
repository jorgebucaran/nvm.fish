source (status dirname)/fixtures/sandbox.fish

nvm install 20 >/dev/null
nvm install 22 >/dev/null

@test "use --silent suppresses standard output" -z "$(nvm use --silent 20)"

nvm &>/dev/null
@test "nvm aborts without a command" $status -eq 2

nvm foo &>/dev/null
@test "nvm aborts with an unknown command" $status -eq 2

nvm --silent &>/dev/null
@test "nvm --silent aborts without a command" $status -eq 2
