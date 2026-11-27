#!/usr/bin/env bash
# Links the dotfiles into $HOME. Needs stow (installed by arch/setup.sh).
set -euo pipefail
cd "$(dirname "$0")"

# The restore below would discard uncommitted work.
if ! git diff --quiet; then
	echo "repo has uncommitted changes; commit or stash them first" >&2
	exit 1
fi

# Apps write their data under these. If they don't exist yet, stow links the
# whole directory into this repo instead of the files inside it.
mkdir -p ~/.config ~/.local/bin ~/.local/share/applications

# --adopt moves files that are already in the way (the installer's default
# ~/.bashrc) into the repo so stow can link them; restore puts ours back.
stow --adopt .
git restore .
