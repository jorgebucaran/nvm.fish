function _nvm_index --description="List available Node versions"
    test -s $nvm_data/.index || return
    set --local versions (string split \n <$nvm_data/.index)
    set --local releases (string match --invert -- "*-alpha*" $versions)
    set --local latest (contains --index -- $releases[1] $versions)
    set --query nvm_alpha && set latest 1
    set versions[$latest] (string split " " -- $versions[$latest])[1]" latest"
    string join \n -- $versions
end
