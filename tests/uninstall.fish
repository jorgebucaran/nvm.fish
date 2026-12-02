source (status dirname)/fixtures/sandbox.fish

nvm install 20
nvm install 22

nvm uninstall 20
@test "uninstall deletes the version" ! -e $nvm_data/v20.20.2

nvm uninstall 20
@test "uninstall fails if the version is not installed" $status -eq 1

nvm uninstall 22
@test "uninstall takes the version in use off PATH" -z "$(nvm current)"

set --append PATH (status dirname)/fixtures/system
nvm uninstall system
@test "uninstall fails for your system's Node" $status -eq 1
