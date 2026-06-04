#!/usr/bin/env bash

user_template="/home/$SUDO_USER/.config/noctalia/user-templates.toml"
render_header "🧩 Installing Noctalia-Shell color sync..."

run_cmd cp "$PROJECT_ROOT/theme.template.conf" "$STATE_DIR/"
run_cmd chmod 666 "$STATE_DIR/theme.conf"

run_cmd ini_set $user_template templates.sddm input_path "\"$STATE_DIR/theme.template.conf\""
run_cmd ini_set $user_template templates.sddm output_path "\"$STATE_DIR/theme.conf\""

run_cmd chown $SUDO_USER $user_template
render_info "Remember to activate user-templates in noctalia-shell and refresh your theme to update sddm!"
