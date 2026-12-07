source (status dirname)/fixtures/sandbox.fish

nvm install 22.11.0
nvm install 22
nvm install 20

nvm use 22
@test 'use 22 switches to the newest 22.x.x version you have' \
    "$(nvm current)" = v22.23.5

nvm use 18
@test 'use fails if the version is not installed' $status -eq 1
@test 'use keeps the version in use if the version is not installed' \
    "$(nvm current)" = v22.23.5

cd $TMPDIR
nvm use ''
@test 'use with an empty argument and no .nvmrc exits with status 2' $status -eq 2

nvm use 20
@test 'use prints the Node version, the npm version and the path to node' \
    "$(nvm use 22)" = "Now using Node v22.23.5 (npm 10.9.9) $nvm_data/v22.23.5/bin/node"
@test 'use prints nothing if the version is already in use' -z "$(nvm use 22)"

set --append PATH (status dirname)/fixtures/system
@test 'use leaves out the npm version if there is no npm' \
    "$(nvm use system)" = "Now using Node v22.0.0 $(status dirname)/fixtures/system/node"
@test 'use system switches to the Node installed without nvm' "$(nvm current)" = system
@test "use system takes nvm's version off PATH" \
    "$(command --search node)" = "$(status dirname)/fixtures/system/node"

set --erase PATH[-1]
nvm use system
@test 'use system fails if your system has no Node' $status -eq 1
