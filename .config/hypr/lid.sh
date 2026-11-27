#!/usr/bin/env bash
# Conditional lid handling for Hyprland

# Keep in sync with the LG rule in hyprland.lua.
LG='desc:LG Electronics LG HDR 5K 311NTYT3P010'
LG_MODE='3440x1440@59.973'

# Applies a monitor rule. Prefers the lua API, falls back to hyprlang keyword syntax.
monitor_rule() {
  local lua=$1 keyword=$2
  [[ $(hyprctl eval "hl.monitor({ $lua })" 2>&1) == ok* ]] || hyprctl keyword monitor "$keyword"
}

case "$1" in
  close)
    # Disable internal panel ONLY if an external monitor is present (clamshell).
    # With no external, do nothing — let systemd-logind suspend the machine.
    if hyprctl monitors | grep '^Monitor' | grep -qv 'Monitor eDP-1'; then
      monitor_rule 'output = "eDP-1", disabled = true' "eDP-1, disable"
      # The LG's 3440x1440 modeset is rejected while eDP-1 is lit (the iGPU
      # can't drive both), and Hyprland never retries its 1080p fallback.
      monitor_rule "output = \"$LG\", mode = \"$LG_MODE\", position = \"0x0\", scale = 1" "$LG, $LG_MODE, 0x0, 1"
    fi
    ;;
  open)
    # Re-enable eDP-1 only if it was actually disabled (i.e. clamshell wake).
    if ! hyprctl monitors | grep -q 'Monitor eDP-1'; then
      # disabled = false is required: hl.monitor merges into the existing rule,
      # so without it the earlier disable sticks and the panel stays off.
      monitor_rule 'output = "eDP-1", mode = "preferred", position = "auto", scale = 1, disabled = false' "eDP-1, preferred, auto, 1"
    fi
    ;;
esac
