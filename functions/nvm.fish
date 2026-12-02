set --query XDG_DATA_HOME || set --local XDG_DATA_HOME ~/.local/share
set --query nvm_data || set --global nvm_data $XDG_DATA_HOME/nvm

function nvm --description "A Node version manager for Fish"
    argparse --ignore-unknown s/silent -- $argv || return

    set --local cmd $argv[1]
    set --local ver $argv[2]

    if test -z "$cmd"
        nvm --help >&2
        return 2
    end

    if test -z "$ver" && contains -- "$cmd" install use
        for name in .nvmrc .node-version
            if set file (_nvm_find_up $PWD $name) && string trim <$file | read ver
                break
            end
        end

        if test -z "$ver"
            echo "nvm: no version and no .nvmrc or .node-version file" >&2
            return 2
        end
    end

    set --local given_version $ver

    switch "$cmd"
        case -v --version
            echo "nvm, version 3.0.0"
        case -h --help
            echo "Usage: nvm install <version>    Download and switch to the specified Node version"
            echo "       nvm install              Download and switch to the version in the nearest .nvmrc file"
            echo "       nvm use <version>        Switch the current shell to the specified Node version"
            echo "       nvm use                  Switch the current shell to the version in the nearest .nvmrc file"
            echo "       nvm deactivate           Remove the Node version in use from PATH"
            echo "       nvm list                 List installed Node versions"
            echo "       nvm list <regex>         List installed Node versions matching a regular expression"
            echo "       nvm list-remote          List available Node versions to install"
            echo "       nvm list-remote <regex>  List available Node versions matching a regular expression"
            echo "       nvm current              Print the Node version in use"
            echo "       nvm uninstall <version>  Uninstall the specified Node version"
            echo "Options:"
            echo "       -s, --silent             Suppress non-error messages"
            echo "       -v, --version            Display version"
            echo "       -h, --help               Display help"
            echo "Variables:"
            echo "       nvm_arch                 Override architecture, e.g. x64-musl"
            echo "       nvm_mirror               Use a mirror for downloading Node"
            echo "       nvm_default_version      Set the default version for new shells"
            echo "       nvm_default_packages     Install npm packages globally each time nvm install switches to a version"
            echo "       nvm_data                 Set the directory where nvm keeps Node versions"
            echo "       nvm_alpha                Include alpha versions in latest and version numbers"
            echo "Examples:"
            echo "       nvm install latest       Install the newest version of Node"
            echo "       nvm install alpha        Install the newest alpha version of Node"
            echo "       nvm use 14.15.1          Switch to Node version 14.15.1"
            echo "       nvm use system           Switch to your system's Node"
        case install
            _nvm_index_update || return

            _nvm_index | string match --entire --regex -- (_nvm_version_regex $ver) | read ver alias

            if test -z "$ver"
                echo "nvm: invalid version number or name: \"$given_version\"" >&2
                return 1
            end

            if test ! -e $nvm_data/$ver
                set --local os (command uname -s | string lower)
                set --local ext tar.gz
                set --local arch (command uname -m)
                set --local tar_cmd tar
                set --local target $nvm_data/$ver

                switch $os
                    case aix
                        set arch ppc64
                    case sunos linux darwin
                    case {msys_nt,mingw\*_nt}\*
                        set os win
                        set ext zip
                        set tar_cmd bsdtar
                        set target $nvm_data/$ver/bin
                    case \*
                        echo "nvm: unsupported operating system: \"$os\"" >&2
                        return 1
                end

                switch $arch
                    case i\*86
                        set arch x86
                    case x86_64
                        set arch x64
                    case arm64
                        string match --quiet --regex "v(?<major>\d+)" $ver

                        if test "$os" = darwin -a $major -lt 16
                            set arch x64
                        end
                    case armv6 armv6l
                        set arch armv6l
                    case armv7 armv7l
                        set arch armv7l
                    case armv8 armv8l aarch64
                        set arch arm64
                end

                set --query nvm_arch && set arch $nvm_arch
                set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

                set --local dir "node-$ver-$os-$arch"
                set --local url $nvm_mirror/$ver/$dir.$ext
                set --local archive $nvm_data/$ver/$dir.$ext
                set --local progress silent

                command mkdir -p $target

                if ! set --query _flag_silent
                    isatty stderr && set progress progress-bar

                    echo "Installing Node $ver $alias"
                    echo "Downloading $url"
                end >&2

                set --local http_code (command curl \
                    --disable \
                    --fail \
                    --location \
                    --$progress \
                    --output $archive \
                    --write-out "%{http_code}" $url)
                set --local error (_nvm_download_error $status $http_code)

                test $progress = progress-bar && echo -en "\033[F\033[2K" >&2

                if test -n "$error"
                    command rm -rf $nvm_data/$ver
                    echo "nvm: cannot download Node $ver: \"$url\" ($error)" >&2
                    return 1
                end

                if ! command $tar_cmd --extract --gzip --strip-components=1 --directory $target --file $archive 2>/dev/null
                    command rm -rf $nvm_data/$ver
                    echo "nvm: cannot extract Node $ver" >&2
                    return 1
                end

                command rm $archive
            end

            if ! contains -- $ver (_nvm_current)
                set --query nvm_current_version && _nvm_version_deactivate $nvm_current_version
                _nvm_version_activate $ver

                set --query nvm_default_packages[1] && command npm install --global $_flag_silent $nvm_default_packages

                set --query _flag_silent || printf "Now using Node %s (npm %s) %s\n" (_nvm_node_info)
            end
        case use
            test $ver = default && test -n "$nvm_default_version" && set ver $nvm_default_version

            _nvm_list | string match --entire --regex -- (_nvm_version_regex $ver) | read ver __

            if test -z "$ver"
                echo "nvm: not installed: \"$given_version\"" >&2
                return 1
            end

            if ! contains -- $ver (_nvm_current)
                set --query nvm_current_version && _nvm_version_deactivate $nvm_current_version
                test $ver != system && _nvm_version_activate $ver

                set --query _flag_silent || printf "Now using Node %s (npm %s) %s\n" (_nvm_node_info)
            end
        case deactivate
            set --query nvm_current_version || return 0

            set ver $nvm_current_version
            _nvm_version_deactivate $ver

            set --query _flag_silent || printf "Deactivated Node %s\n" $ver
        case uninstall
            if test -z "$ver"
                echo "nvm: not enough arguments for command: \"$cmd\"" >&2
                return 2
            end

            test $ver = default && test -n "$nvm_default_version" && set ver $nvm_default_version

            _nvm_list |
                string match --invert system |
                string match --entire --regex -- (_nvm_version_regex $ver) |
                read ver __

            if test -z "$ver"
                echo "nvm: not installed: \"$given_version\"" >&2
                return 1
            end

            _nvm_version_deactivate $ver

            command rm -rf $nvm_data/$ver

            set --query _flag_silent || printf "Uninstalled Node %s %s\n" $ver (_nvm_unexpand_tilde "$nvm_data/$ver/bin/node")
        case current
            _nvm_current
        case ls list
            _nvm_list | _nvm_list_format "$argv[2]" (_nvm_current)
        case lsr {ls,list}-remote
            _nvm_index_update || return

            set --local index (_nvm_index)

            for line in (_nvm_installed $index)
                set --local i (contains --index -- $line $index) && set index[$i] "$line ✓"
            end

            string join \n -- $index | _nvm_list_format "$argv[2]" (_nvm_current)
        case \*
            echo "nvm: unknown command or option: \"$cmd\" (see nvm -h for usage)" >&2
            return 2
    end
end

function _nvm_find_up --argument-names path file
    while ! test -e "$path/$file"
        set path (string replace --regex -- '/[^/]*$' "" $path) || return
    end

    echo $path/$file
end

function _nvm_index_update
    set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

    set --local url $nvm_mirror/index.tab
    set --local file $nvm_data/.index.tab

    command mkdir -p $nvm_data

    set --local http_code (command curl \
        --disable \
        --compressed \
        --fail \
        --location \
        --silent \
        --output $file \
        --write-out "%{http_code}" $url)
    set --local error (_nvm_download_error $status $http_code)

    if test -n "$error"
        command rm -f $file
        echo "nvm: cannot download the Node index: \"$url\" ($error)" >&2
        return 1
    end

    for row in (string split \n <$file)[2..-1]
        set --local columns (string split \t -- $row)
        test $columns[1] = v0.9.12 && break

        if test "$columns[10]" = -
            echo $columns[1]
        else
            echo $columns[1] lts/$columns[10]
        end
    end | string lower >$nvm_data/.index

    command rm $file
end

function _nvm_index
    test -s $nvm_data/.index || return

    set --local index (string split \n <$nvm_data/.index)
    set --local releases (string match --invert -- "*-alpha*" $index)
    set --local latest (contains --index -- $releases[1] $index)
    set --query nvm_alpha && set latest 1

    set index[$latest] "$index[$latest] latest"

    string join \n -- $index
end

function _nvm_version_regex --argument-names ver
    string match --quiet --ignore-case -- alpha "$ver" && echo -alpha && return

    set --local number (string replace --all --regex -- '^v|\.$|/\*$' '' $ver | string escape --style=regex)
    set --query nvm_alpha || string match --quiet -- "*alpha*" "$ver" || set number $number'(?!\S*-alpha)'

    if string match --quiet --regex -- '^\d' $number
        echo '^v'$number'(?:[. ]|$)'
    else
        string lower '\b'$number'(?:/\w+)?(?: |$)'
    end
end

function _nvm_download_error --argument-names curl_status http_code
    if test -n "$http_code" && test $http_code -ge 400
        switch $http_code
            case 401
                echo "401 Unauthorized"
            case 403
                echo "403 Forbidden"
            case 404
                echo "404 Not Found"
            case 429
                echo "429 Too Many Requests"
            case 500
                echo "500 Internal Server Error"
            case 502
                echo "502 Bad Gateway"
            case 503
                echo "503 Service Unavailable"
            case 504
                echo "504 Gateway Timeout"
            case \*
                echo $http_code
        end
    else if test $curl_status -ne 0
        switch $curl_status
            case 5
                echo "cannot resolve proxy"
            case 6
                echo "cannot resolve host"
            case 7
                echo "cannot connect"
            case 18
                echo "download incomplete"
            case 23
                echo "cannot write file"
            case 28
                echo "timed out"
            case 35
                echo "TLS handshake failed"
            case 56
                echo "connection lost"
            case 60
                echo "certificate not trusted"
            case \*
                echo "curl error $curl_status"
        end
    end
end

function _nvm_current
    set --local node (command --search node) || return 1

    if set --query nvm_current_version && test "$node" = "$nvm_data/$nvm_current_version/bin/node"
        echo $nvm_current_version
    else
        echo system
    end
end

function _nvm_version_deactivate --argument-names ver
    if test "$nvm_current_version" = "$ver"
        set --erase nvm_current_version
    end

    if set --local i (contains --index -- $nvm_data/$ver/bin $PATH)
        set --erase PATH[$i]
    end
end

function _nvm_version_activate --argument-names ver
    set --global --export nvm_current_version $ver
    set --prepend PATH $nvm_data/$ver/bin
end

function _nvm_node_info
    set --local npm (command --search npm) &&
        set --local npm_package_json (builtin realpath $npm | string replace --filter -- bin/npm-cli.js package.json)
    test -n "$npm_package_json" || set --local npm_version (test -n "$npm" && command $npm --version)

    _nvm_unexpand_tilde (command node --eval "
        console.log(process.version)
        console.log(process.argv[1] ? require(process.argv[1]).version : process.argv[2])
        console.log(process.execPath)
    " "$npm_package_json" "$npm_version")
end

function _nvm_list
    _nvm_installed (_nvm_index)

    if command --all node | string match --quiet --invert -- "$nvm_data/*"
        echo system
    end
end

function _nvm_unexpand_tilde
    set --local home (string escape --style=regex -- ~)
    string replace --regex -- "^$home/" \~/ $argv
end

function _nvm_list_format --argument-names regex current
    read --null --local input
    set --local lines (string split --no-empty \n -- $input | string match --entire --regex -- "(?n)$regex")
    set --query lines[1] || return

    set --local versions (string split --fields 1 " " -- $lines)
    set --local width (string length -- (string pad -- $versions)[1])

    for line in $lines[-1..1]
        string match --quiet --regex -- '^(?<ver>\S+)(?<tags>.*)' $line
        set --local marker "   "
        test "$ver" = "$current" && set marker " ▶ "
        printf "%s%"$width"s%s\n" $marker $ver $tags
    end
end

function _nvm_installed
    set --local paths $nvm_data/v*/
    set --local regex (string replace --regex -- '.*/(.+)/$' '$1' $paths | string escape --style=regex | string join '|')
    test -n "$regex" && string match --entire --regex -- "^(?:$regex)(?: |\$)" $argv
end
