#!/bin/bash
# Setup rclone with GDrive using encrypted config from Cirrus CI secret
set -e

RCLONE_DIR="$HOME/.config/rclone"
mkdir -p "$RCLONE_DIR"

if [ -z "$RCLONE_CONFIG" ]; then
  echo "WARNING: RCLONE_CONFIG secret not set. GDrive upload/download will be skipped."
  # Create a dummy config so rclone commands don't crash
  cat > "$RCLONE_DIR/rclone.conf" << 'EOF'
# No GDrive configured - set RCLONE_CONFIG secret in Cirrus CI
EOF
  exit 0
fi

# Decode the base64-encoded rclone config
echo "$RCLONE_CONFIG" | base64 -d > "$RCLONE_DIR/rclone.conf"
echo "rclone configured successfully."
rclone listremotes
