#
# ~/.bashrc
#

# If not running interactively, don't do anything
[[ $- != *i* ]] && return

alias l='ls -lFha --color=auto'
alias grep='grep --color=auto'
PS1='[\u@\h \W]\$ '

# uv, claude and other user installs; before uwsm so the session inherits it.
case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) export PATH="$HOME/.local/bin:$PATH" ;; esac

if uwsm check may-start; then
	exec uwsm start hyprland.desktop
fi

function open () {
  xdg-open "$@">/dev/null 2>&1
}

export EDITOR=vim

