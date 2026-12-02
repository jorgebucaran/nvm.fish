source (status dirname)/fixtures/sandbox.fish

nvm install 22
@test "current prints the version in use" "$(nvm current)" = v22.23.5

nvm uninstall 22
@test "current fails if there is no Node" (nvm current) $status -eq 1
