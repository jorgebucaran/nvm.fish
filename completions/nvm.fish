complete --command nvm --exclusive
complete --command nvm --short v --long version --description 'Display version'
complete --command nvm --short h --long help --description 'Display help'
complete --command nvm --short s --long silent --description 'Suppress non-error messages'

complete --command nvm --exclusive --condition __fish_use_subcommand --arguments install --description 'Download and switch to the specified Node version'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments use --description 'Switch the current shell to the specified Node version'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments deactivate --description 'Remove the Node version in use from PATH'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments list --description 'List installed Node versions'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments list-remote --description 'List available Node versions to install'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments current --description 'Print the Node version in use'
complete --command nvm --exclusive --condition __fish_use_subcommand --arguments uninstall --description 'Uninstall the specified Node version'

complete --command nvm --exclusive --condition '__fish_seen_subcommand_from install' --arguments '(
    _nvm_index | string split " "
)'
complete --command nvm --exclusive --condition '__fish_seen_subcommand_from use' --arguments '(
    _nvm_list | string split " "
)'
complete --command nvm --exclusive --condition '__fish_seen_subcommand_from uninstall' --arguments '(
    _nvm_list | string split " " | string match --invert system
)'
complete --command nvm --exclusive --condition '__fish_seen_subcommand_from install use uninstall' --arguments '(
    test -n "$nvm_default_version"
    and echo default
)'
