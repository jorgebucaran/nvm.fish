source (status dirname)/fixtures/sandbox.fish

set output (nvm install lts)
@test 'install writes only the result to standard output' "$(count $output)" -eq 1
@test 'install lts installs the newest LTS version' "$(nvm current)" = v26.13.1
@test "install puts the version's node first on PATH" \
    "$(command --search node)" = $nvm_data/v26.13.1/bin/node

nvm install jod
@test 'install jod installs the newest version in the Jod LTS line' \
    "$(nvm current)" = v22.23.5
@test 'install takes the previous version off PATH' \
    (contains -- $nvm_data/v26.13.1/bin $PATH) $status -eq 1

nvm install latest
@test 'install latest installs the newest version' "$(nvm current)" = v26.13.1

nvm install 22
@test 'install 22 installs the newest 22.x.x version' "$(nvm current)" = v22.23.5

nvm install 22.11.0
@test 'install 22.11.0 installs that version exactly' "$(nvm current)" = v22.11.0

nvm install 22.1
@test 'install 22.1 installs v22.1.0, not v22.11.0' "$(nvm current)" = v22.1.0

nvm install v20.20.2
@test 'install accepts a v in front of the version' "$(nvm current)" = v20.20.2

nvm install 99
@test 'install fails if no version matches' $status -eq 1
@test 'install keeps the version in use if no version matches' "$(nvm current)" = v20.20.2

cd $TMPDIR
nvm install ''
@test 'install with an empty argument and no .nvmrc exits with status 2' $status -eq 2

uname_stub_s=Darwin uname_stub_m=arm64 nvm install v15.3.0
@test 'install gets the x64 build of Node 15 and older on an Apple Silicon Mac' \
    $status -eq 0

nvm install alpha
@test 'install alpha installs the newest alpha version' \
    "$(nvm current)" = v27.0.0-alpha.0.1.0
@test 'install prints nothing if the version is already in use' -z "$(nvm install alpha)"

set --global nvm_mirror https://nodejs.org/index-only
nvm install lts
@test 'install switches to a version you have without downloading it' \
    "$(nvm current)" = v26.13.1

set --erase nvm_mirror
nvm uninstall 26
fish --command 'curl_stub_kill=$fish_pid nvm install 26'
@test "install doesn't count a stopped install as installed" -z "$(nvm list v26)"

nvm install 26
@test 'install installs a version again after a stopped install' \
    "$(nvm current)" = v26.13.1
@test 'install leaves no temporary folders behind after a stopped install' \
    "$(count $nvm_data/.*/)" -eq 0
