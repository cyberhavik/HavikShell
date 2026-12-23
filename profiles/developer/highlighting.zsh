typeset -A ZSH_HIGHLIGHT_STYLES

# Commands
ZSH_HIGHLIGHT_STYLES[command]='fg=cyan,bold'
ZSH_HIGHLIGHT_STYLES[builtin]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[alias]='fg=blue,bold'
ZSH_HIGHLIGHT_STYLES[function]='fg=magenta,bold'
ZSH_HIGHLIGHT_STYLES[hashed-command]='fg=cyan,bold'

# Keywords / precommands
ZSH_HIGHLIGHT_STYLES[reserved-word]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[precommand]='fg=yellow,bold'

# Arguments & Substitutions
ZSH_HIGHLIGHT_STYLES[command-substitution]='fg=white'
ZSH_HIGHLIGHT_STYLES[process-substitution]='fg=white'

# Quotes
ZSH_HIGHLIGHT_STYLES[single-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[double-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[dollar-quoted-argument]='fg=green'
ZSH_HIGHLIGHT_STYLES[back-quoted-argument]='fg=green'

# Paths & Globbing
ZSH_HIGHLIGHT_STYLES[path]='fg=blue,underline'
ZSH_HIGHLIGHT_STYLES[path_prefix]='fg=blue,underline'
ZSH_HIGHLIGHT_STYLES[globbing]='fg=yellow'

# Errors & Comments & Options
ZSH_HIGHLIGHT_STYLES[command-error]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[unknown-token]='fg=red,bold'
ZSH_HIGHLIGHT_STYLES[comment]='fg=242'
ZSH_HIGHLIGHT_STYLES[single-hyphen-option]='fg=yellow,bold'
ZSH_HIGHLIGHT_STYLES[double-hyphen-option]='fg=yellow,bold'
