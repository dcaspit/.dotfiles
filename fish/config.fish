
# >>> conda initialize >>>
# !! Contents within this block are managed by 'conda init' !!
if test -f /Users/daniel.caspit/miniconda3/bin/conda
    eval /Users/daniel.caspit/miniconda3/bin/conda "shell.fish" "hook" $argv | source
else
    if test -f "/Users/daniel.caspit/miniconda3/etc/fish/conf.d/conda.fish"
        . "/Users/daniel.caspit/miniconda3/etc/fish/conf.d/conda.fish"
    else
        set -x PATH "/Users/daniel.caspit/miniconda3/bin" $PATH
    end
end
# <<< conda initialize <<<

