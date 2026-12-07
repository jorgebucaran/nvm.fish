source (status dirname)/fixtures/sandbox.fish

nvm use default
@test 'use default fails if nvm_default_version is not set' $status -eq 1

nvm_default_version='' nvm use default
@test 'use default fails if nvm_default_version is empty' $status -eq 1

fish --command 'nvm install lts'

@test "a new shell doesn't switch versions if nvm_default_version is empty" \
    -z "$(nvm_default_version='' fish --interactive --command 'nvm current')"

@test 'a new shell switches to nvm_default_version' \
    "$(nvm_default_version=lts fish --interactive --command 'nvm current')" = v26.13.1

nvm_default_version=lts nvm use default
@test 'use default switches to nvm_default_version' "$(nvm current)" = v26.13.1

nvm_default_version=v22.11.0 nvm install default
@test 'install default installs nvm_default_version' "$(nvm current)" = v22.11.0
