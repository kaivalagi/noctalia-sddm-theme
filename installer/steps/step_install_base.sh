#!/usr/bin/env bash

SDDM_CONF="/etc/sddm.conf"
render_header "📂 Installing theme files..."

# Create state dir (writable)
run_cmd mkdir -p "$STATE_DIR"
run_cmd mkdir -p "$STATE_DIR/Assets"

# Copy theme files to state dir
run_cmd cp -ra "$PROJECT_ROOT/Assets"/* "$STATE_DIR/Assets/"
run_cmd cp -r "$PROJECT_ROOT/Components" "$STATE_DIR/"
run_cmd cp "$PROJECT_ROOT/Main.qml" "$STATE_DIR/"
run_cmd cp "$PROJECT_ROOT/Globals.qml" "$STATE_DIR/"
run_cmd cp "$PROJECT_ROOT/qmldir" "$STATE_DIR/"
run_cmd cp "$PROJECT_ROOT/metadata.desktop" "$STATE_DIR/"
run_cmd cp "$PROJECT_ROOT/theme.conf" "$STATE_DIR/"

# Create DEST_DIR as symlink to STATE_DIR for SDDM discovery
if [[ "$DEST_DIR" != "$STATE_DIR" ]]; then
  run_cmd rm -rf "$DEST_DIR" 2>/dev/null || true
  run_cmd ln -sf "$STATE_DIR" "$DEST_DIR"
fi

render_info "Theme files installed to $STATE_DIR"

render_subheader "⚙️ Activating theme..."

run_cmd set_sddm_config

# Set theme to noctalia
CUR_THEME=$(ini_get $SDDM_CONF Theme Current)
run_cmd ini_set $SDDM_CONF Theme Current.bak $CUR_THEME
run_cmd ini_set $SDDM_CONF Theme Current $PROJECT_NAME
render_info "Theme activated!"
