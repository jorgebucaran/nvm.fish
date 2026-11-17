source (status dirname)/fixtures/sandbox.fish

@echo "Switching versions"

nvm install 22.11.0 >/dev/null
nvm install 22 >/dev/null
nvm install 20 >/dev/null

nvm use 22 >/dev/null
@test "use 22 switches to the newest 22.x.x version you have" (nvm current) = v22.23.5

nvm use 18 &>/dev/null
@test "use fails if the version is not installed" $status -eq 1
@test "use keeps the version in use if the version is not installed" (nvm current) = v22.23.5

cd $TMPDIR
nvm use 20 >/dev/null
nvm use "" &>/dev/null
@test "use fails with an empty version and no .nvmrc" $status -eq 1
@test "use keeps the version in use with an empty version and no .nvmrc" (nvm current) = v20.20.2

nvm use 20 >/dev/null
@test "use prints the Node version, the npm version and the path to node" \
    "$(nvm use 22)" = "Now using Node v22.23.5 (npm 10.9.9) $nvm_data/v22.23.5/bin/node"
@test "use prints nothing if the version is already in use" -z "$(nvm use 22)"

@test "current prints the version in use" "$(nvm current)" = v22.23.5

set --append PATH (status dirname)/fixtures/system

nvm use system >/dev/null
@test "use system switches to the Node installed without nvm.fish" (nvm current) = system
@test "use system takes nvm.fish's version off PATH" (command --search node) = (status dirname)/fixtures/system/node

set --erase PATH[-1]

nvm use system &>/dev/null
@test "use system fails if there is no system Node" $status -eq 1
