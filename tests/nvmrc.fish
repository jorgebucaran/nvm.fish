source (status dirname)/fixtures/sandbox.fish

@echo "The .nvmrc file"

command mkdir -p $TMPDIR/project/src
cd $TMPDIR/project/src

echo v22.11.0 >$TMPDIR/project/.nvmrc
nvm install >/dev/null
@test "install installs the version in the nearest .nvmrc" (nvm current) = v22.11.0

echo jod >$TMPDIR/project/.nvmrc
nvm install >/dev/null
@test "install accepts a name in .nvmrc" (nvm current) = v22.23.5

printf " v22.11.0 \r\n" >$TMPDIR/project/.nvmrc
nvm use >/dev/null
@test "use ignores spaces and Windows line endings in .nvmrc" (nvm current) = v22.11.0

command rm $TMPDIR/project/.nvmrc
echo jod >$TMPDIR/project/.node-version
nvm use >/dev/null
@test "use reads .node-version too" (nvm current) = v22.23.5

command rm $TMPDIR/project/.node-version
nvm use &>/dev/null
@test "use fails if there is no version and no .nvmrc" $status -eq 1
@test "use keeps the version in use if there is no version and no .nvmrc" (nvm current) = v22.23.5
