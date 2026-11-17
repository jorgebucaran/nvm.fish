function _nvm_installed --description="Select the installed versions from index lines"
    set --local paths $nvm_data/v*/
    set --local regex (string replace --regex -- '.*/(.+)/$' '$1' $paths | string escape --style=regex | string join '|')
    set --query regex[1] && string match --entire --regex -- "^(?:$regex)(?: |\$)" $argv
end
