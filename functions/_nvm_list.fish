function _nvm_list --description="List installed Node versions"
    for line in (_nvm_index)
        test -d $nvm_data/(string split " " -- $line)[1] && echo $line
    end

    if command --all node | string match --quiet --invert --regex -- "^$nvm_data"
        echo system
    end
end
