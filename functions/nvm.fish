set --query XDG_DATA_HOME || set --local XDG_DATA_HOME ~/.local/share
set --query nvm_data || set --global nvm_data $XDG_DATA_HOME/nvm

function nvm --description 'A Node version manager for Fish'
    argparse --ignore-unknown s/silent -- $argv || return

    set --local command $argv[1]
    set --local given_version $argv[2]

    if ! set --query argv[1]
        nvm --help >&2
        return 2
    end

    if test -z "$given_version" && contains -- "$command" install use
        for name in .nvmrc .node-version
            set --local dir $PWD

            while ! test -e $dir/$name
                set dir (string replace --regex -- '/[^/]+$' '' $dir) || break
            end

            if test -e $dir/$name
                string trim <$dir/$name | read given_version && break
            end
        end

        if test -z "$given_version"
            echo 'nvm: no version and no .nvmrc or .node-version file' >&2
            return 2
        end
    end

    if test "$given_version" = default && test -n "$nvm_default_version"
        set given_version $nvm_default_version
    end

    switch "$command"
        case -v --version
            echo 'nvm, version 3.1.0'
        case -h --help
            echo 'Usage: nvm install <version>    Download and switch to the specified Node version'
            echo '       nvm install              Download and switch to the version in the nearest .nvmrc file'
            echo '       nvm use <version>        Switch the current shell to the specified Node version'
            echo '       nvm use                  Switch the current shell to the version in the nearest .nvmrc file'
            echo '       nvm deactivate           Remove the Node version in use from PATH'
            echo '       nvm list                 List installed Node versions'
            echo '       nvm list <regex>         List installed Node versions matching a regular expression'
            echo '       nvm list-remote          List available Node versions to install'
            echo '       nvm list-remote <regex>  List available Node versions matching a regular expression'
            echo '       nvm current              Print the Node version in use'
            echo '       nvm uninstall <version>  Uninstall the specified Node version'
            echo 'Options:'
            echo '       -s, --silent             Suppress non-error messages'
            echo '       -v, --version            Display version'
            echo '       -h, --help               Display help'
            echo 'Variables:'
            echo '       nvm_arch                 Override architecture, e.g. x64-musl'
            echo '       nvm_mirror               Use a mirror for downloading Node'
            echo '       nvm_default_version      Set the default version for new shells'
            echo '       nvm_default_packages     Install npm packages globally each time nvm install downloads a version'
            echo '       nvm_data                 Set the directory where nvm keeps Node versions'
            echo '       nvm_alpha                Include alpha versions in latest and version numbers'
            echo 'Examples:'
            echo '       nvm install latest       Install the newest version of Node'
            echo '       nvm install alpha        Install the newest alpha version of Node'
            echo '       nvm use 14.15.1          Switch to Node version 14.15.1'
            echo '       nvm use system           Switch to your system Node'
        case install
            _nvm_index_update || return

            _nvm_index |
                string match --entire --regex -- (_nvm_version_regex $given_version) |
                read --local resolved_version alias

            if test -z "$resolved_version"
                echo "nvm: version not found: '$given_version'" >&2
                return 1
            end

            if test -e $nvm_data/$resolved_version
                nvm use $_flag_silent $resolved_version
                return
            end

            set --local os (command uname -s | string lower)
            set --local ext tar.gz
            set --local arch (command uname -m)
            set --local tar_cmd tar
            set --local temp $nvm_data/.temp.$fish_pid
            set --local target $temp/$resolved_version

            switch $os
                case aix
                    set arch ppc64
                case sunos linux darwin
                case 'msys_nt*' 'mingw*_nt*'
                    set os win
                    set ext zip
                    set tar_cmd bsdtar
                    set target $temp/$resolved_version/bin
                case '*'
                    echo "nvm: unsupported operating system: '$os'" >&2
                    return 1
            end

            switch $arch
                case 'i*86'
                    set arch x86
                case x86_64
                    set arch x64
                case arm64
                    set --local major (string replace --regex -- '^v(\d+).*' '$1' $resolved_version)

                    if test $os = darwin && test $major -lt 16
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

            set --local dir "node-$resolved_version-$os-$arch"
            set --local url $nvm_mirror/$resolved_version/$dir.$ext
            set --local archive $temp/$dir.$ext
            set --local progress silent

            for temp_dir in $nvm_data/.temp.*
                set --local pid (string replace -- $nvm_data/.temp. '' $temp_dir)
                command kill -0 $pid 2>/dev/null || command rm -rf $temp_dir
            end

            command rm -rf $temp
            command mkdir -p $target

            if ! set --query _flag_silent
                isatty stderr && set progress progress-bar

                echo "Installing Node $resolved_version $alias"
                echo "Downloading $url"
            end >&2

            set --local error (_nvm_download $url $archive --$progress)

            test $progress = progress-bar && echo -n \e\[F\e\[2K >&2

            if set --query error[1]
                command rm -rf $temp
                echo "nvm: cannot download Node $resolved_version: '$url' ($error)" >&2
                return 1
            end

            if ! command $tar_cmd \
                    --extract \
                    --gzip \
                    --strip-components=1 \
                    --directory $target --file $archive 2>/dev/null
                command rm -rf $temp
                echo "nvm: cannot extract Node $resolved_version" >&2
                return 1
            end

            test -e $nvm_data/$resolved_version || command mv $temp/$resolved_version $nvm_data/$resolved_version
            command rm -rf $temp

            nvm use $_flag_silent $resolved_version

            if set --query nvm_default_packages[1]
                command npm install --global $_flag_silent $nvm_default_packages || true
            end
        case use
            _nvm_list |
                string match --entire --regex -- (_nvm_version_regex $given_version) |
                string split --fields 1 ' ' |
                read --local resolved_version

            if test -z "$resolved_version"
                echo "nvm: not installed: '$given_version'" >&2
                return 1
            end

            contains -- $resolved_version (_nvm_current) && return

            if set --query nvm_current_version
                _nvm_version_deactivate $nvm_current_version
            end

            test $resolved_version = system || _nvm_version_activate $resolved_version

            set --query _flag_silent && return

            _nvm_node_info |
                read --line --local node_version npm_version node_path

            if test -n "$npm_version"
                echo "Now using Node $node_version (npm $npm_version) $node_path"
            else
                echo "Now using Node $node_version $node_path"
            end
        case deactivate
            set --query nvm_current_version || return 0

            set --local current_version $nvm_current_version
            _nvm_version_deactivate $current_version

            set --query _flag_silent || printf 'Deactivated Node %s\n' $current_version
        case uninstall
            if test -z "$given_version"
                echo "nvm: not enough arguments for command: '$command'" >&2
                return 2
            end

            _nvm_list |
                string match --invert system |
                string match --entire --regex -- (_nvm_version_regex $given_version) |
                string split --fields 1 ' ' |
                read --local resolved_version

            if test -z "$resolved_version"
                echo "nvm: not installed: '$given_version'" >&2
                return 1
            end

            _nvm_version_deactivate $resolved_version

            command rm -rf $nvm_data/$resolved_version

            if ! set --query _flag_silent
                printf 'Uninstalled Node %s %s\n' $resolved_version (
                    _nvm_unexpand_tilde "$nvm_data/$resolved_version/bin/node"
                )
            end
        case current
            _nvm_current
        case ls list
            _nvm_list | _nvm_list_format "$argv[2]" (_nvm_current)
        case lsr {ls,list}-remote
            _nvm_index_update || return

            set --local index (_nvm_index)

            for line in (_nvm_installed $index)
                if set --local i (contains --index -- $line $index)
                    set index[$i] "$line ✓"
                end
            end

            string join \n -- $index | _nvm_list_format "$argv[2]" (_nvm_current)
        case '*'
            echo "nvm: unknown command or option: '$command' (see nvm -h for usage)" >&2
            return 2
    end
end

function _nvm_index_update --description 'Download the Node index'
    set --query nvm_mirror || set --local nvm_mirror https://nodejs.org/dist

    set --local url $nvm_mirror/index.tab
    set --local file $nvm_data/.index.tab

    command mkdir -p $nvm_data

    set --local error (_nvm_download $url $file --compressed --silent 2>/dev/null)

    if set --query error[1]
        command rm -f $file
        echo "nvm: cannot download the Node index: '$url' ($error)" >&2
        return 1
    end

    for row in (string split \n <$file)[2..]
        set --local columns (string split \t -- $row)

        if test "$columns[10]" = -
            echo $columns[1]
        else
            echo $columns[1] lts/$columns[10]
        end
    end | string lower >$nvm_data/.index

    command rm $file
end

function _nvm_index --description 'List available Node versions'
    test -s $nvm_data/.index || return

    set --local index (string split \n <$nvm_data/.index)
    set --local releases (string match --invert -- '*-alpha*' $index)
    set --local latest (contains --index -- $releases[1] $index)
    set --query nvm_alpha && set latest 1

    set index[$latest] "$index[$latest] latest"

    string join \n -- $index
end

function _nvm_version_regex --description 'Print a regex that matches a version number or name' --argument-names v
    if string match --quiet --ignore-case -- alpha $v
        echo -alpha
        return
    end

    if string match --quiet --regex -- '^v?\d' $v
        set --local number (
            string trim --left --chars v -- $v |
                string trim --right --chars . |
                string escape --style=regex
        )

        if ! set --query nvm_alpha && ! string match --quiet -- '*alpha*' $v
            set number $number'(?!\S*-alpha)'
        end

        echo '^v'$number'(?:[. ]|$)'
    else
        set --local name (
            string lower -- $v |
                string replace -- 'lts/*' lts |
                string escape --style=regex
        )
        echo '\b'$name'(?:/\w+)?(?: |$)'
    end
end

function _nvm_download --description 'Download a file, and print the reason if it fails' --argument-names url file
    command curl \
        --disable \
        --location \
        --output $file \
        --write-out '%{http_code}\n%{errormsg}' $argv[3..] $url |
        read --line --local http_code curl_error
    set --local curl_status $pipestatus[1]

    switch "$http_code $curl_status"
        case '4*' '5*'
            echo "HTTP $http_code"
        case '* 0'
        case '*'
            if test -n "$curl_error"
                echo $curl_error
            else
                echo "curl error $curl_status"
            end
    end
end

function _nvm_current --description 'Print the Node version in use'
    set --local node (command --search node) || return 1

    if set --query nvm_current_version &&
            test "$node" = "$nvm_data/$nvm_current_version/bin/node"
        echo $nvm_current_version
    else
        echo system
    end
end

function _nvm_version_deactivate --description 'Deactivate a Node version in the current shell' --argument-names v
    if test "$nvm_current_version" = "$v"
        set --erase nvm_current_version
    end

    if set --local i (contains --index -- $nvm_data/$v/bin $PATH)
        set --erase PATH[$i]
    end
end

function _nvm_version_activate --description 'Activate a Node version in the current shell' --argument-names v
    set --global --export nvm_current_version $v
    set --prepend PATH $nvm_data/$v/bin
end

function _nvm_node_info --description 'Print the Node version, npm version and path of the Node in use'
    set --local npm (command --search npm)
    set --local npm_package_json (
        test -n "$npm" &&
            builtin realpath $npm |
                string replace --filter -- bin/npm-cli.js package.json
    )
    set --local npm_version (
        test -n "$npm" && test -z "$npm_package_json" && command $npm --version
    )

    _nvm_unexpand_tilde (command node --eval '
        console.log(process.version)
        console.log(process.argv[1] ? require(process.argv[1]).version : process.argv[2])
        console.log(process.execPath)
    ' "$npm_package_json" "$npm_version")
end

function _nvm_list --description 'List installed Node versions'
    _nvm_installed (_nvm_index)

    if command --all node | string match --quiet --invert -- "$nvm_data/*"
        echo system
    end
end

function _nvm_unexpand_tilde --description 'Replace $HOME with ~ in $argv'
    set --local home (string escape --style=regex -- ~)
    string replace --regex -- "^$home/" '~/' $argv
end

function _nvm_list_format --description 'Print versions as a table, marking the one in use' --argument-names regex current
    read --null --local input
    set --local lines (
        string split --no-empty \n -- $input |
            string match --entire --regex -- "(?n)$regex"
    )
    set --query lines[1] || return

    set --local versions (string split --fields 1 ' ' -- $lines)
    set --local width (string length -- (string pad -- $versions)[1])

    for line in $lines[-1..1]
        set --local v (string split --fields 1 ' ' -- $line)
        set --local tags (string replace -- $v '' $line)
        set --local marker '   '
        test "$v" = "$current" && set marker ' ▶ '
        printf '%s%*s%s\n' $marker $width $v $tags
    end
end

function _nvm_installed --description 'Select installed versions from the Node index'
    set --local paths $nvm_data/v*/
    set --local regex (
        string replace --regex -- '.*/(.+)/$' '$1' $paths |
            string escape --style=regex |
            string join '|'
    )
    if test -n "$regex"
        string match --entire --regex -- "^(?:$regex)(?: |\$)" $argv
    end
end
