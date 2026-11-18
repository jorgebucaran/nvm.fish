source (status dirname)/fixtures/sandbox.fish

@echo nvm_mirror

nvm list-remote >/dev/null

set --global nvm_mirror https://unreachable.example

nvm install 22 &>/dev/null
@test "install fails if it cannot reach the mirror" $status -eq 1
@test "install leaves nothing behind when the download fails" ! -e $nvm_data/v22.23.5

set --global nvm_mirror https://nodejs.org/missing
set index "$(command cat $nvm_data/.index)"

nvm list-remote &>/dev/null
@test "list-remote fails if the mirror has no Node index" $status -eq 1
@test "list-remote leaves the old Node index alone if the mirror has no Node index" \
    "$(command cat $nvm_data/.index)" = $index
