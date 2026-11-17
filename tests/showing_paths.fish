source (status dirname)/fixtures/sandbox.fish

@echo "Showing paths"

nvm install 22 >/dev/null
@test "uninstall shows the full path for a path outside the home directory" \
    "$(nvm uninstall 22)" = "Uninstalling Node v22.23.5 $nvm_data/v22.23.5/bin/node"

set --global nvm_data ~/.nvm

nvm install 22 >/dev/null
nvm install 26 >/dev/null
@test "use shows ~ for a path in the home directory" \
    "$(nvm use 22)" = "Now using Node v22.23.5 (npm 10.9.9) ~/.nvm/v22.23.5/bin/node"
@test "uninstall shows ~ for a path in the home directory" \
    "$(nvm uninstall 22)" = "Uninstalling Node v22.23.5 ~/.nvm/v22.23.5/bin/node"
nvm uninstall --silent 26

set --global nvm_data $TMPDIR$HOME/nvm

nvm install 22 >/dev/null
@test "uninstall shows ~ only at the start of a path" \
    "$(nvm uninstall 22)" = "Uninstalling Node v22.23.5 $nvm_data/v22.23.5/bin/node"

set --global nvm_data {$HOME}2/nvm

nvm install 22 >/dev/null
@test "uninstall shows ~ only for the whole home directory" \
    "$(nvm uninstall 22)" = "Uninstalling Node v22.23.5 $nvm_data/v22.23.5/bin/node"
