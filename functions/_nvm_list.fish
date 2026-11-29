function _nvm_list --description "List installed Node versions"
    _nvm_installed (_nvm_index)

    if command --all node | string match --quiet --invert -- "$nvm_data/*"
        echo system
    end
end
