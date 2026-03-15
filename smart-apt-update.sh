apt-smart() {
    local TARGET_DIR="/var/lib/apt"
    local STATE_FILE="$HOME/.apt_state.hash"
    
    # 1. Generate current state fingerprint (filenames + timestamps)
    local current_hash=$(find "$TARGET_DIR" -maxdepth 2 -not -path '*/partial*' -printf "%p %T@\n" 2>/dev/null | sort | sha256sum)

    # 2. Check if state has changed
    if [ ! -f "$STATE_FILE" ] || [ "$current_hash" != "$(cat "$STATE_FILE")" ]; then
        echo "--> State changed in $TARGET_DIR. Running update..."
        sudo apt update && echo "$current_hash" > "$STATE_FILE"
    else
        echo "--> No changes in $TARGET_DIR. Skipping update."
    fi

    # 3. Run the rest of the command (install, upgrade, etc.) if arguments exist
    if [ $# -gt 0 ]; then
        sudo apt "$@"
    fi
}