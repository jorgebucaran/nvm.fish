source (status dirname)/fixtures/sandbox.fish

nvm install 20
nvm install 22

@test "use --silent suppresses standard output" -z "$(nvm use --silent 20)"

nvm
@test "nvm exits with status 2 without a command" $status -eq 2

nvm foo
@test "nvm exits with status 2 on an unknown command" $status -eq 2

nvm --silent
@test "nvm --silent exits with status 2 without a command" $status -eq 2
