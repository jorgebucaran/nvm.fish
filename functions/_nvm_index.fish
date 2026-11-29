function _nvm_index --description "List available Node versions"
    test -s $nvm_data/.index || return

    set --local index (string split \n <$nvm_data/.index)
    set --local releases (string match --invert -- "*-alpha*" $index)
    set --local latest (contains --index -- $releases[1] $index)
    set --query nvm_alpha && set latest 1

    set index[$latest] "$index[$latest] latest"

    string join \n -- $index
end
