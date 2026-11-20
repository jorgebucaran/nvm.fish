source (status dirname)/fixtures/sandbox.fish

@echo "Installing versions"

set output (nvm install lts 2>/dev/null)
@test "install writes only the result to standard output" (count $output) -eq 1
@test "install lts installs the newest LTS version" (nvm current) = v26.13.1
@test "install puts the version's node first on PATH" (command --search node) = $nvm_data/v26.13.1/bin/node

nvm install jod >/dev/null
@test "install jod installs the newest version in the Jod LTS line" (nvm current) = v22.23.5
@test "install takes the previous version off PATH" (contains -- $nvm_data/v26.13.1/bin $PATH) $status -eq 1

nvm install latest >/dev/null
@test "install latest installs the newest version" (nvm current) = v26.13.1

nvm install 22 >/dev/null
@test "install 22 installs the newest 22.x.x version" (nvm current) = v22.23.5

nvm install 22.11.0 >/dev/null
@test "install 22.11.0 installs that version exactly" (nvm current) = v22.11.0

nvm install 22.1 >/dev/null
@test "install 22.1 installs v22.1.0, not v22.11.0" (nvm current) = v22.1.0

nvm install v20.20.2 >/dev/null
@test "install accepts a v in front of the version" (nvm current) = v20.20.2

nvm install 99 &>/dev/null
@test "install fails if no version matches" $status -eq 1
@test "install keeps the version in use if no version matches" (nvm current) = v20.20.2

cd $TMPDIR
nvm install "" &>/dev/null
@test "install fails with an empty version and no .nvmrc" $status -eq 1
@test "install keeps the version in use with an empty version and no .nvmrc" (nvm current) = v20.20.2

uname_s=Darwin uname_m=arm64 nvm install v15.3.0 >/dev/null
@test "install gets the x64 build of Node 15 and older on an Apple Silicon Mac" $status -eq 0

nvm install alpha >/dev/null
@test "install alpha installs the newest alpha version" (nvm current) = v27.0.0-alpha.0.1.0
@test "install prints nothing if the version is already in use" -z "$(nvm install alpha)"

set --global nvm_mirror https://nodejs.org/index-only
nvm install lts >/dev/null
@test "install switches to a version you have without downloading it" (nvm current) = v26.13.1
