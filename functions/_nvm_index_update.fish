function _nvm_index_update --description="Download the list of available Node versions"
    set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

    command mkdir -p $nvm_data

    set --local index (command curl -q --compressed --fail --location --silent $nvm_mirror/index.tab)

    if test $status -ne 0
        echo "nvm: Can't update index, host unavailable: \"$nvm_mirror\"" >&2
        return 1
    end

    for line in $index[2..-1]
        set --local columns (string split \t -- $line)
        test $columns[1] = v0.9.12 && break

        if test "$columns[10]" = -
            echo $columns[1]
        else
            echo $columns[1] lts/$columns[10]
        end
    end | string lower >$nvm_data/.index
end
