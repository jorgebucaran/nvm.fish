source (status dirname)/fixtures/sandbox.fish

@echo nvm_arch

set --global nvm_arch x64-musl
@test "install downloads the build for nvm_arch" \
    (nvm install 22 2>&1 | string match --quiet -- "*/node-v22.23.5-linux-x64-musl.tar.gz*") $status -eq 0
@test "install switches to the nvm_arch build" (nvm current) = v22.23.5
