set --query XDG_DATA_HOME || set --local XDG_DATA_HOME ~/.local/share
set --query nvm_data || set --global nvm_data $XDG_DATA_HOME/nvm

function nvm --description "Node version manager"
    argparse --ignore-unknown s/silent -- $argv || return

    set --local cmd $argv[1]
    set --local ver $argv[2]

    if set --query _flag_silent && ! set --query cmd[1]
        echo "nvm: Version number not specified (see nvm -h for usage)" >&2
        return 1
    end

    if ! set --query ver[1] && contains -- "$cmd" install use
        for file in .nvmrc .node-version
            if set file (_nvm_find_up $PWD $file) && string trim <$file | read ver
                break
            end
        end

        if ! set --query ver[1]
            echo "nvm: Invalid version or missing \".nvmrc\" file" >&2
            return 1
        end
    end

    set --local their_version $ver

    switch "$cmd"
        case -v --version
            echo "nvm, version 2.2.18"
        case "" -h --help
            echo "Usage: nvm install <version>    Download and activate the specified Node version"
            echo "       nvm install              Install the version specified in the nearest .nvmrc file"
            echo "       nvm use <version>        Activate the specified Node version in the current shell"
            echo "       nvm use                  Activate the version specified in the nearest .nvmrc file"
            echo "       nvm list                 List installed Node versions"
            echo "       nvm list-remote          List available Node versions to install"
            echo "       nvm list-remote <regex>  List Node versions matching a given regex pattern"
            echo "       nvm current              Print the currently-active Node version"
            echo "       nvm uninstall <version>  Uninstall the specified Node version"
            echo "Options:"
            echo "       -s, --silent             Suppress standard output"
            echo "       -v, --version            Print the version of nvm"
            echo "       -h, --help               Print this help message"
            echo "Variables:"
            echo "       nvm_arch                 Override architecture, e.g. x64-musl"
            echo "       nvm_mirror               Use a mirror for downloading Node binaries"
            echo "       nvm_default_version      Set the default version for new shells"
            echo "       nvm_default_packages     Install a list of packages every time a Node version is installed"
            echo "       nvm_data                 Set a custom directory for storing nvm data"
            echo "       nvm_alpha                Include alpha versions in latest and version numbers"
            echo "Examples:"
            echo "       nvm install latest       Install the latest version of Node"
            echo "       nvm install alpha        Install the latest alpha version of Node"
            echo "       nvm use 14.15.1          Use Node version 14.15.1"
            echo "       nvm use system           Activate the system's Node version"

        case install
            _nvm_index_update

            _nvm_index | string match --entire --regex -- (_nvm_version_match $ver) | read ver alias

            if ! set --query ver[1]
                echo "nvm: Invalid version number or alias: \"$their_version\"" >&2
                return 1
            end

            if test ! -e $nvm_data/$ver
                set --local os (command uname -s | string lower)
                set --local ext tar.gz
                set --local arch (command uname -m)
                set --local tarcmd tar

                switch $os
                    case aix
                        set arch ppc64
                    case sunos linux darwin
                    case {msys_nt,mingw\*_nt}\*
                        set os win
                        set ext zip
                        set tarcmd bsdtar
                    case \*
                        echo "nvm: Unsupported operating system: \"$os\"" >&2
                        return 1
                end

                switch $arch
                    case i\*86
                        set arch x86
                    case x86_64
                        set arch x64
                    case arm64
                        string match --regex --quiet "v(?<major>\d+)" $ver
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

                command mkdir -p $nvm_data/$ver

                if ! set --query _flag_silent
                    echo -e "Installing Node \x1b[1m$ver\x1b[22m $alias"
                    echo -e "Fetching \x1b[4m$url\x1b[24m\x1b[7m"
                end

                command curl -q $_flag_silent --progress-bar --location $url |
                    command $tarcmd --extract --gzip --directory $nvm_data/$ver 2>/dev/null

                if test "$pipestatus" != "0 0"
                    command rm -rf $nvm_data/$ver
                    echo -e "\033[F\33[2K\x1b[0mnvm: Invalid mirror or host unavailable: \"$url\"" >&2
                    return 1
                end

                set --query _flag_silent || echo -en "\033[F\33[2K\x1b[0m"

                if test "$os" = win
                    command mv $nvm_data/$ver/$dir $nvm_data/$ver/bin
                else
                    command mv $nvm_data/$ver/$dir/* $nvm_data/$ver
                    command rm -rf $nvm_data/$ver/$dir
                end
            end

            if ! contains -- $ver (_nvm_current)
                set --query nvm_current_version && _nvm_version_deactivate $nvm_current_version
                _nvm_version_activate $ver

                set --query nvm_default_packages[1] && command npm install --global $_flag_silent $nvm_default_packages
            end

            set --query _flag_silent || printf "Now using Node %s (npm %s) %s\n" (_nvm_node_info)
        case use
            test $ver = default && test -n "$nvm_default_version" && set ver $nvm_default_version

            _nvm_list | string match --entire --regex -- (_nvm_version_match $ver) | read ver __

            if ! set --query ver[1]
                echo "nvm: Can't use Node \"$their_version\", version must be installed first" >&2
                return 1
            end

            if ! contains -- $ver (_nvm_current)
                set --query nvm_current_version && _nvm_version_deactivate $nvm_current_version
                test $ver != system && _nvm_version_activate $ver
            end

            set --query _flag_silent || printf "Now using Node %s (npm %s) %s\n" (_nvm_node_info)
        case uninstall
            if test -z "$ver"
                echo "nvm: Not enough arguments for command: \"$cmd\"" >&2
                return 1
            end

            test $ver = default && test -n "$nvm_default_version" && set ver $nvm_default_version

            _nvm_list | string match --entire --regex -- (_nvm_version_match $ver) | read ver __

            if ! set --query ver[1]
                echo "nvm: Node version not installed or invalid: \"$their_version\"" >&2
                return 1
            end

            set --query _flag_silent || printf "Uninstalling Node %s %s\n" $ver (_nvm_unexpand_tilde "$nvm_data/$ver/bin/node")

            _nvm_version_deactivate $ver

            command rm -rf $nvm_data/$ver
        case current
            _nvm_current
        case ls list
            _nvm_list | _nvm_list_format "$argv[2]" (_nvm_current)
        case lsr {ls,list}-remote
            _nvm_index_update || return
            for line in (_nvm_index)
                if test -d $nvm_data/(string split " " -- $line)[1]
                    echo "$line ✓"
                else
                    echo $line
                end
            end | _nvm_list_format "$argv[2]" (_nvm_current)
        case \*
            echo "nvm: Unknown command or option: \"$cmd\" (see nvm -h for usage)" >&2
            return 1
    end
end

function _nvm_find_up --argument-names path file
    if test -e "$path/$file"
        echo $path/$file
    else
        test ! -z "$path" || return
        _nvm_find_up (string replace --regex -- '/[^/]*$' "" $path) $file
    end
end

function _nvm_version_match --argument-names ver
    string match --quiet --ignore-case -- alpha "$ver" && echo -alpha && return

    set --local number (string replace --all --regex -- '^v|\.$' '' $ver | string escape --style=regex)
    set --query nvm_alpha || string match --quiet -- "*alpha*" "$ver" || set number $number'(?!\S*-alpha)'

    if string match --quiet --regex -- '^\d' $number
        echo '^v'$number'(?:[. ]|$)'
    else
        string lower '\b'$ver'(?:/\w+)?(?: |$)'
    end
end

function _nvm_list_format --argument-names regex current
    read --null --local input
    set --local lines (string split --no-empty \n -- $input | string match --entire --regex -- "(?n)$regex")
    set --query lines[1] || return

    set --local versions (string split --fields 1 " " -- $lines)
    set --local width (string length -- (string pad -- $versions)[1])

    for line in $lines[-1..1]
        set --local columns (string split --max 1 " " -- $line)
        set --local marker "   "
        test "$columns[1]" = "$current" && set marker " ▶ "
        printf "%s%"$width"s %s\n" $marker $columns[1] "$columns[2]"
    end
end

function _nvm_current
    set --local node (command --search node) || return

    if set --query nvm_current_version && test "$node" = "$nvm_data/$nvm_current_version/bin/node"
        echo $nvm_current_version
    else
        echo system
    end
end

function _nvm_node_info
    set --local npm (command --search npm) &&
        set --local npm_package_json (builtin realpath $npm | string replace --filter -- bin/npm-cli.js package.json)
    set --query npm_package_json[1] || set --local npm_version (set --query npm[1] && command $npm --version)

    _nvm_unexpand_tilde (command node --eval "
        console.log(process.version)
        console.log(process.argv[1] ? require(process.argv[1]).version : process.argv[2])
        console.log(process.execPath)
    " "$npm_package_json" "$npm_version")
end

function _nvm_unexpand_tilde
    set --local home (string escape --style=regex -- ~)
    string replace --regex -- "^$home/" \~/ $argv
end
