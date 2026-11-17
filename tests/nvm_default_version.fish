source (status dirname)/fixtures/sandbox.fish

@echo nvm_default_version

@test "use default prints nvm's error if nvm_default_version is not set" \
    "$(nvm use default 2>&1)" = "nvm: Can't use Node \"default\", version must be installed first"

nvm_default_version="" nvm use default &>/dev/null
@test "use default fails if nvm_default_version is empty" $status -eq 1

fish --command "nvm install lts" >/dev/null

@test "a new shell switches to no version if nvm_default_version is empty" \
    -z "$(nvm_default_version="" fish --interactive --command "nvm current")"

@test "a new shell switches to nvm_default_version" \
    (nvm_default_version=lts fish --interactive --command "nvm current") = v26.13.1

nvm_default_version=lts nvm use default >/dev/null
@test "use default switches to nvm_default_version" (nvm current) = v26.13.1
