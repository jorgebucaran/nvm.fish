source (status dirname)/fixtures/sandbox.fish

@echo "Installing nvm.fish"

fish --command "emit nvm_install" >/dev/null
@test "the install event downloads the Node index" -s $nvm_data/.index

command rm $nvm_data/.index

fish --command "emit nvm_update" >/dev/null
@test "the update event downloads the Node index again" -s $nvm_data/.index
