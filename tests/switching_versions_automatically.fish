source (status dirname)/fixtures/sandbox.fish

@echo "Switching versions automatically"

command mkdir -p $TMPDIR/project/src
echo v22.23.5 >$TMPDIR/project/.nvmrc

echo "function nvm_auto_use --on-variable PWD
    nvm use 2>/dev/null
end

nvm_auto_use" >$XDG_CONFIG_HOME/fish/conf.d/nvm_auto_use.fish

nvm install 22 >/dev/null
nvm install 22.11.0 >/dev/null

cd $TMPDIR

@test "nvm_auto_use switches to the version in .nvmrc when you cd into a project" \
    "$(fish --command "cd $TMPDIR/project/src; nvm current")" = "\
Now using Node v22.23.5 (npm 10.9.9) $nvm_data/v22.23.5/bin/node
v22.23.5"

@test "nvm_auto_use keeps the version when you leave the project" \
    "$(fish --command "cd $TMPDIR/project/src; cd $TMPDIR; nvm current")" = "\
Now using Node v22.23.5 (npm 10.9.9) $nvm_data/v22.23.5/bin/node
v22.23.5"

cd $TMPDIR/project/src

@test "nvm_auto_use switches a shell that opens inside a project" "$(fish --command "nvm current")" = "\
Now using Node v22.23.5 (npm 10.9.9) $nvm_data/v22.23.5/bin/node
v22.23.5"
