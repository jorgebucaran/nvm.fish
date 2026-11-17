source (status dirname)/fixtures/sandbox.fish

@echo "Uninstalling nvm.fish"

nvm install 22 >/dev/null

set data $nvm_data
emit nvm_uninstall

@test "the uninstall event deletes nvm_data" ! -e $data
@test "the uninstall event takes node off PATH" -z "$(command --search node)"
@test "the uninstall event erases nvm.fish's variables" -z "$(set --names | string match -- 'nvm*')"
