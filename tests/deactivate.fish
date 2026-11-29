source (status dirname)/fixtures/sandbox.fish

nvm install 22 >/dev/null
nvm deactivate >/dev/null
@test "deactivate takes the version in use off PATH" -z "$(command --search node)"

@test "deactivate prints nothing if no version is in use" -z "$(nvm deactivate)"
