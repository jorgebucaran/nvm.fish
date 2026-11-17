source (status dirname)/fixtures/sandbox.fish

@echo nvm_default_packages

set --global nvm_default_packages pnpm typescript

@test "install installs nvm_default_packages with the new version's npm" \
    "$(nvm install --silent 22)" = "npm install --global --silent pnpm typescript"
