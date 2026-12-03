set --local root (path resolve (status dirname)/../..)

command mkdir -p $XDG_CONFIG_HOME/fish/{functions,completions,conf.d}
command ln -s $root/functions/*.fish $XDG_CONFIG_HOME/fish/functions
command ln -s $root/completions/*.fish $XDG_CONFIG_HOME/fish/completions
command ln -s $root/conf.d/*.fish $XDG_CONFIG_HOME/fish/conf.d

command mkdir $TMPDIR/bin
command ln -s (status fish-path) (command --search cat gzip kill mkdir mv rm tar) $TMPDIR/bin
set PATH $root/tests/stubs $TMPDIR/bin

set --erase nvm_current_version
