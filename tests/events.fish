source (status dirname)/fixtures/sandbox.fish

emit nvm_install
@test "nvm_install downloads the Node index" -s $nvm_data/.index

command rm $nvm_data/.index
emit nvm_update
@test "nvm_update downloads the Node index again" -s $nvm_data/.index

nvm install 22 >/dev/null
set data $nvm_data
emit nvm_uninstall
@test "nvm_uninstall deletes nvm_data" ! -e $data
@test "nvm_uninstall takes node off PATH" -z "$(command --search node)"
@test "nvm_uninstall erases nvm.fish's variables" -z "$(set --names | string match -- 'nvm*')"
