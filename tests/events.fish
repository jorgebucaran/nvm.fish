source (status dirname)/fixtures/sandbox.fish

@test "nvm_install prints nothing" -z "$(fish --command "emit nvm_install" 2>&1)"
@test "nvm_install downloads the Node index" -s $nvm_data/.index

command rm $nvm_data/.index
fish --command "emit nvm_update" >/dev/null
@test "nvm_update downloads the Node index again" -s $nvm_data/.index

nvm install 22 >/dev/null
set data $nvm_data
emit nvm_uninstall
@test "nvm_uninstall deletes nvm_data" ! -e $data
@test "nvm_uninstall takes node off PATH" -z "$(command --search node)"
@test "nvm_uninstall erases nvm.fish's variables" -z "$(set --names | string match -- 'nvm*')"
