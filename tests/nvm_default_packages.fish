source (status dirname)/fixtures/sandbox.fish

set --global nvm_default_packages pnpm typescript
@test "install installs nvm_default_packages with the new version's npm" \
    "$(nvm install --silent 22)" = 'npm install --global --silent pnpm typescript'

nvm install --silent 20
@test "install doesn't install nvm_default_packages for a version you already have" \
    -z "$(nvm install --silent 22)"
