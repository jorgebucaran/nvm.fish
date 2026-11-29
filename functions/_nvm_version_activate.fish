function _nvm_version_activate --description "Activate a Node version in the current shell" --argument-names ver
    set --global --export nvm_current_version $ver
    set --prepend PATH $nvm_data/$ver/bin
end
