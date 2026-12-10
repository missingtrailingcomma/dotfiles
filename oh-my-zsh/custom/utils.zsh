# Be Polite.
alias please='sudo'

# Always enable colored `grep` output
# Note: `GREP_OPTIONS="--color=auto"` is deprecated, hence the alias usage.
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

# Enable aliases to be sudo’ed and disable zsh autocorrection for sudo
alias sudo='nocorrect sudo '

# shortcuts
alias j="jobs"

# util
alias timer='echo "Timer started. Stop with Ctrl-D." && date && time cat && date'

alias week='date +%V'

alias ip="curl -fsSL https://api.ipify.org; echo"
if [[ "$(uname -s)" == "Darwin" ]]; then
  alias localip="ipconfig getifaddr en0"
else
  alias localip="hostname -I | awk '{print \$1}'"
fi
alias ips="ifconfig -a | grep -o 'inet6\? \(addr:\)\?\s\?\(\(\([0-9]\+\.\)\{3\}[0-9]\+\)\|[a-fA-F0-9:]\+\)' | awk '{ sub(/inet6? (addr:)? ?/, \"\"); print }'"

alias urlencode='python3 -c "import sys, urllib.parse as ul; print(ul.quote_plus(sys.argv[1]))"'

# Intuitive map function
# For example, to list all directories that contain a certain file:
# find . -name .gitattributes | map dirname
alias map="xargs -n1"
