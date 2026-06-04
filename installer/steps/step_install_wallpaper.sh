#!/usr/bin/env bash

render_header "🧩 Installing Noctalia-Shell wallpaper sync..."

run_cmd cp "$PROJECT_ROOT/sync-shell-wallpaper.sh" "$STATE_DIR/"

render_info "Add the following script to noctalia hooks and change your wallpaper after"
echo "------------------------------------------------"
echo "$STATE_DIR/sync-shell-wallpaper.sh"
echo "------------------------------------------------"
