source (status dirname)/fixtures/sandbox.fish

@echo "Uninstalling versions"

nvm install 20 >/dev/null
nvm install 22 >/dev/null

nvm uninstall 20 >/dev/null
@test "uninstall deletes the version" ! -e $nvm_data/v20.20.2

nvm uninstall 20 &>/dev/null
@test "uninstall fails if the version is not installed" $status -eq 1

nvm uninstall 22 >/dev/null
@test "uninstall takes the version you are using off PATH" -z "$(nvm current)"
@test "current fails if there is no Node" (nvm current) $status -eq 1

set --append PATH (status dirname)/fixtures/system
nvm uninstall system &>/dev/null
@test "uninstall fails for your system's Node" $status -eq 1
