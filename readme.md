One branch per machine, named after its hostname.

## New machine

1. Install Arch with `archinstall` (Hyprland profile is fine; uwsm and the
   rest come from the package list).
2. `git clone <this repo> ~/dotfiles && cd ~/dotfiles`, then
   `git switch -c <hostname> origin/<closest machine>`.
3. `./arch/setup.sh` installs packages, services, groups and the mDNS
   lookup. Log out and back in for the new groups.
4. `./setup.sh` links the dotfiles into `$HOME`.
5. Reboot. Logging in on tty1 starts Hyprland.

Then adjust `.config/hypr/hyprland.lua` for the hardware: monitor rules,
`eDP-1` in `lid.sh`, scale.

## Updating package lists

    pacman -Qqen > arch/pacman.txt
    pacman -Qqem | grep -v -- '-debug$' > arch/yay.txt

## mDNS

If `.local` names stop resolving, check:

- /etc/nsswitch.conf
- /etc/systemd/resolved.conf
- /etc/avahi/avahi-daemon.conf
