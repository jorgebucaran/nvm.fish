function _nvm_index_update --description "Download the Node index"
    set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

    set --local url $nvm_mirror/index.tab
    set --local file $nvm_data/.index.tab

    command mkdir -p $nvm_data

    set --local http_code (command curl --disable --compressed --fail --location --silent --output $file --write-out "%{http_code}" $url)
    set --local error (_nvm_download_error $status $http_code)

    if test -n "$error"
        command rm -f $file
        echo "nvm: cannot download the Node index: \"$url\" ($error)" >&2
        return 1
    end

    set --local table (string split \n <$file)
    command rm $file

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
