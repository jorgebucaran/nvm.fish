set --query XDG_DATA_HOME || set --local XDG_DATA_HOME ~/.local/share
set --query nvm_mirror || set --global nvm_mirror https://nodejs.org/dist
set --query nvm_data || set --global nvm_data $XDG_DATA_HOME/nvm

function _nvm_install --on-event nvm_install --on-event nvm_update
    echo "Downloading the Node distribution index..." 2>/dev/null
    _nvm_index_update
end

function _nvm_uninstall --on-event nvm_uninstall
    command rm -rf $nvm_data

    set --query nvm_current_version && _nvm_version_deactivate $nvm_current_version

    set --erase (set --names | string match -- "nvm*")

    functions --erase (functions --all | string match -- "_nvm_*")
end

status is-interactive || exit

if set --query nvm_default_version && ! contains -- "$nvm_data/$nvm_current_version/bin" $PATH
    nvm use --silent $nvm_default_version
end
