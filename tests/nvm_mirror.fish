source (status dirname)/fixtures/sandbox.fish

@echo nvm_mirror

nvm install 20 >/dev/null
nvm install 26 >/dev/null

set --global nvm_mirror https://unreachable.example
nvm install 20 &>/dev/null
@test "install fails for a version you have if it cannot reach the mirror" $status -eq 1
@test "install keeps the version in use if it cannot reach the mirror" (nvm current) = v26.13.1

set --global nvm_mirror https://nodejs.org/index-only
nvm install 22 &>/dev/null
@test "install fails when the download fails" $status -eq 1
@test "install leaves nothing behind when the download fails" ! -e $nvm_data/v22.23.5

set --global nvm_mirror https://nodejs.org/missing
set index "$(command cat $nvm_data/.index)"
nvm list-remote &>/dev/null
@test "list-remote fails if the mirror has no Node index" $status -eq 1
@test "list-remote leaves the old Node index alone if the mirror has no Node index" \
    "$(command cat $nvm_data/.index)" = $index
