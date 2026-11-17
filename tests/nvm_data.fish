source (status dirname)/fixtures/sandbox.fish

@echo nvm_data

nvm install 22 >/dev/null
@test "install puts versions in \$XDG_DATA_HOME/nvm by default" -x $XDG_DATA_HOME/nvm/v22.23.5/bin/node
nvm uninstall --silent 22

set --global nvm_data ~/.nvm

nvm install 22 >/dev/null
@test "install puts versions in nvm_data" -x ~/.nvm/v22.23.5/bin/node
nvm uninstall --silent 22

set --global nvm_data $TMPDIR/a+b/nvm

nvm install 22 >/dev/null
@test "list works with a + in nvm_data" "$(nvm list)" = " ▶ v22.23.5 lts/jod"
