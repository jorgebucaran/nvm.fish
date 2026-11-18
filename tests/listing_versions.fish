source (status dirname)/fixtures/sandbox.fish

@echo "Listing versions"

@test "list-remote shows the versions you can install" "$(nvm list-remote jod)" = "\
   v22.11.0 lts/jod
   v22.23.5 lts/jod"

nvm install 20 >/dev/null
nvm install 26 >/dev/null
nvm install 22 >/dev/null

@test "list shows the installed versions, oldest first, and marks the one in use" "$(nvm list)" = "\
   v20.20.2 lts/iron
 ▶ v22.23.5 lts/jod
   v26.13.1 lts/lithium latest"

@test "list filters versions with a regular expression" "$(nvm list jod)" = " ▶ v22.23.5 lts/jod"

@test "list-remote marks the versions you have" "$(nvm list-remote jod)" = "\
   v22.11.0 lts/jod
 ▶ v22.23.5 lts/jod ✓"

set --append PATH (status dirname)/fixtures/system

@test "list shows your system's Node first" "$(nvm list)" = "\
     system
   v20.20.2 lts/iron
 ▶ v22.23.5 lts/jod
   v26.13.1 lts/lithium latest"
