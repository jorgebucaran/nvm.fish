function _nvm_installed --description="Select installed versions from the Node index"
    set --local paths $nvm_data/v*/
    set --local regex (string replace --regex -- '.*/(.+)/$' '$1' $paths | string escape --style=regex | string join '|')
    set --query regex[1] && string match --entire --regex -- "^(?:$regex)(?: |\$)" $argv
end
