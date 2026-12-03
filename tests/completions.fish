source (status dirname)/fixtures/sandbox.fish

nvm install 22

@test "install completes the versions you can install" \
    (contains -- v0.10.0 (complete --do-complete "nvm install ")) $status -eq 0
@test "use completes only the versions you have" \
    (contains -- v0.10.0 (complete --do-complete "nvm use ")) $status -eq 1

set --append PATH (status dirname)/fixtures/system

@test "use completes system" \
    (contains -- system (complete --do-complete "nvm use ")) $status -eq 0
@test "uninstall does not complete system" \
    (contains -- system (complete --do-complete "nvm uninstall ")) $status -eq 1

set --global nvm_default_version ""
@test "use does not complete default if nvm_default_version is empty" \
    (contains -- default (complete --do-complete "nvm use ")) $status -eq 1

set --global nvm_default_version lts
@test "use completes default if nvm_default_version is set" \
    (contains -- default (complete --do-complete "nvm use ")) $status -eq 0
@test "install completes default if nvm_default_version is set" \
    (contains -- default (complete --do-complete "nvm install ")) $status -eq 0
