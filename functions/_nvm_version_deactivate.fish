function _nvm_version_deactivate --description="Deactivate a Node version in the current shell" --argument-names ver
    if test "$nvm_current_version" = "$ver"
        set --erase nvm_current_version
    end

    if set --local index (contains --index -- $nvm_data/$ver/bin $PATH)
        set --erase PATH[$index]
    end
end
