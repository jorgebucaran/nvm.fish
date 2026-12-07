source (status dirname)/fixtures/sandbox.fish

nvm install 20
nvm install 26

set --global nvm_mirror https://unreachable.example
nvm install 20
@test 'install fails for a version you have if it cannot reach the mirror' $status -eq 1
@test 'install keeps the version in use if it cannot reach the mirror' \
    "$(nvm current)" = v26.13.1

set --global nvm_mirror https://nodejs.org/index-only
nvm install 22
@test "install fails if the mirror doesn't have the version" $status -eq 1
@test 'install leaves nothing behind if the download fails' ! -e $nvm_data/v22.23.5
@test 'install leaves no temporary folders behind if the download fails' \
    "$(count $nvm_data/.*/)" -eq 0

set --global nvm_mirror https://nodejs.org/missing
set index "$(command cat $nvm_data/.index)"
nvm list-remote
@test 'list-remote fails if the mirror has no Node index' $status -eq 1
@test 'list-remote keeps the old Node index if the mirror has none' \
    "$(command cat $nvm_data/.index)" = $index
