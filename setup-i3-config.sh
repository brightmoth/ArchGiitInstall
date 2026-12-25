#!/usr/bin/env bash
# Installs the programs the config needs, then writes ~/.config/i3/config.
set -euo pipefail

if [[ $EUID -eq 0 ]]; then
    echo "Run this without sudo, or the config ends up in root's home." >&2
    exit 1
fi

sudo pacman -S --needed i3 dmenu kitty dex xss-lock networkmanager network-manager-applet psmisc libpulse

dir="$HOME/.config/i3"
mkdir -p "$dir"
new=$(mktemp)

cat > "$new" << 'EOF'
# i3 config file (v4)
set $mod Mod4

# Appearance
font pango:monospace 9
default_border pixel 2
default_floating_border normal 2
hide_edge_borders smart
focus_follows_mouse no
mouse_warping none
popup_during_fullscreen smart

# class                 border  background text    indicator child_border
client.focused          #88c0d0 #88c0d0 #1e222a #88c0d0 #88c0d0
client.focused_inactive #3b4252 #3b4252 #d8dee9 #3b4252 #3b4252
client.unfocused        #2e3440 #2e3440 #aeb7c4 #2e3440 #2e3440
client.urgent           #bf616a #bf616a #ffffff #bf616a #bf616a
client.placeholder      #2e3440 #2e3440 #d8dee9 #2e3440 #2e3440
client.background       #1e222a

# Startup
exec --no-startup-id dex --autostart --environment i3
exec --no-startup-id xss-lock --transfer-sleep-lock -- i3lock --nofork
exec --no-startup-id nm-applet

# Audio keys
set $refresh_i3status killall -SIGUSR1 i3status
bindsym XF86AudioRaiseVolume exec --no-startup-id pactl set-sink-volume @DEFAULT_SINK@ +5% && $refresh_i3status
bindsym XF86AudioLowerVolume exec --no-startup-id pactl set-sink-volume @DEFAULT_SINK@ -5% && $refresh_i3status
bindsym XF86AudioMute exec --no-startup-id pactl set-sink-mute @DEFAULT_SINK@ toggle && $refresh_i3status
bindsym XF86AudioMicMute exec --no-startup-id pactl set-source-mute @DEFAULT_SOURCE@ toggle && $refresh_i3status

# Core controls
floating_modifier $mod
bindsym $mod+Return exec --no-startup-id kitty
bindsym $mod+d exec --no-startup-id dmenu_run -fn 'monospace-10' -nb '#1e222a' -nf '#d8dee9' -sb '#88c0d0' -sf '#1e222a'
bindsym $mod+Shift+q kill
bindsym $mod+f fullscreen toggle
bindsym $mod+Shift+space floating toggle
bindsym $mod+space focus mode_toggle

# Layouts
bindsym $mod+h split h
bindsym $mod+v split v
bindsym $mod+s layout stacking
bindsym $mod+w layout tabbed
bindsym $mod+e layout toggle split

# Focus
bindsym $mod+j focus left
bindsym $mod+k focus down
bindsym $mod+l focus up
bindsym $mod+semicolon focus right
bindsym $mod+Left focus left
bindsym $mod+Down focus down
bindsym $mod+Up focus up
bindsym $mod+Right focus right

# Move windows
bindsym $mod+Shift+j move left
bindsym $mod+Shift+k move down
bindsym $mod+Shift+l move up
bindsym $mod+Shift+semicolon move right
bindsym $mod+Shift+Left move left
bindsym $mod+Shift+Down move down
bindsym $mod+Shift+Up move up
bindsym $mod+Shift+Right move right

bindsym $mod+Tab workspace back_and_forth
bindsym $mod+Shift+minus move scratchpad
bindsym $mod+minus scratchpad show

# Workspaces
set $ws1 "1"
set $ws2 "2"
set $ws3 "3"
set $ws4 "4"
set $ws5 "5"
set $ws6 "6"
set $ws7 "7"
set $ws8 "8"
set $ws9 "9"
set $ws10 "10"

bindsym $mod+1 workspace number $ws1
bindsym $mod+2 workspace number $ws2
bindsym $mod+3 workspace number $ws3
bindsym $mod+4 workspace number $ws4
bindsym $mod+5 workspace number $ws5
bindsym $mod+6 workspace number $ws6
bindsym $mod+7 workspace number $ws7
bindsym $mod+8 workspace number $ws8
bindsym $mod+9 workspace number $ws9
bindsym $mod+0 workspace number $ws10

bindsym $mod+Shift+1 move container to workspace number $ws1
bindsym $mod+Shift+2 move container to workspace number $ws2
bindsym $mod+Shift+3 move container to workspace number $ws3
bindsym $mod+Shift+4 move container to workspace number $ws4
bindsym $mod+Shift+5 move container to workspace number $ws5
bindsym $mod+Shift+6 move container to workspace number $ws6
bindsym $mod+Shift+7 move container to workspace number $ws7
bindsym $mod+Shift+8 move container to workspace number $ws8
bindsym $mod+Shift+9 move container to workspace number $ws9
bindsym $mod+Shift+0 move container to workspace number $ws10

# Resize mode
mode "resize" {
    bindsym j resize shrink width 10 px or 10 ppt
    bindsym k resize grow height 10 px or 10 ppt
    bindsym l resize shrink height 10 px or 10 ppt
    bindsym semicolon resize grow width 10 px or 10 ppt
    bindsym Left resize shrink width 10 px or 10 ppt
    bindsym Down resize grow height 10 px or 10 ppt
    bindsym Up resize shrink height 10 px or 10 ppt
    bindsym Right resize grow width 10 px or 10 ppt
    bindsym Return mode "default"
    bindsym Escape mode "default"
    bindsym $mod+r mode "default"
}
bindsym $mod+r mode "resize"

# Session
bindsym $mod+Shift+c reload
bindsym $mod+Shift+r restart
bindsym $mod+Shift+e exec "i3-nagbar -t warning -m 'Exit i3 and end this session?' -B 'Exit' 'i3-msg exit'"

# Status bar
bar {
    status_command i3status
    position bottom
    mode dock
    font pango:monospace 9
    workspace_buttons yes
    strip_workspace_numbers no
    binding_mode_indicator yes
    separator_symbol "│"

    colors {
        background         #1e222a
        statusline         #d8dee9
        separator          #596273
        focused_workspace  #88c0d0 #88c0d0 #1e222a
        active_workspace   #3b4252 #3b4252 #d8dee9
        inactive_workspace #1e222a #1e222a #8993a3
        urgent_workspace   #bf616a #bf616a #ffffff
        binding_mode       #ebcb8b #ebcb8b #1e222a
    }
}
EOF

i3 -C -c "$new"   # stops here if the config has errors
[[ -f "$dir/config" ]] && cp "$dir/config" "$dir/config.bak"
mv "$new" "$dir/config"
echo "Config installed. In i3, press Super+Shift+R to restart it."
