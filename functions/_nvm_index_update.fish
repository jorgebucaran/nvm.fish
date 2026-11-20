function _nvm_index_update --description="Download the Node index"
    set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

    command mkdir -p $nvm_data

    set --local table (command curl --disable --compressed --fail --location --silent $nvm_mirror/index.tab)

    if test $status -ne 0
        echo "nvm: cannot download the Node index, invalid mirror or host unavailable: \"$nvm_mirror/index.tab\"" >&2
        return 1
    end

    for row in $table[2..-1]
        set --local columns (string split \t -- $row)
        test $columns[1] = v0.9.12 && break

        if test "$columns[10]" = -
            echo $columns[1]
        else
            echo $columns[1] lts/$columns[10]
        end
    end | string lower >$nvm_data/.index
end
