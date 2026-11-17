source (status dirname)/fixtures/sandbox.fish

@echo nvm_alpha

nvm install 27 &>/dev/null
@test "install 27 skips alpha versions" $status -eq 1

set --global nvm_alpha

nvm install 27 >/dev/null
@test "install 27 accepts alpha versions with nvm_alpha" (nvm current) = v27.0.0-alpha.0.1.0

nvm install 22 >/dev/null
nvm use latest >/dev/null
@test "use latest switches to the newest alpha version with nvm_alpha" (nvm current) = v27.0.0-alpha.0.1.0

nvm install 27.0.0 &>/dev/null
@test "install 27.0.0 never installs an alpha version" $status -eq 1
