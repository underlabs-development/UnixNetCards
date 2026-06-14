#!/bin/bash

COMMAND_NAME="netcards"
INSTALL_DIR="/usr/local/bin"
INSTALL_PATH="$INSTALL_DIR/$COMMAND_NAME"

cat > /tmp/$COMMAND_NAME << 'EOF'
#!/bin/bash

# Get only physical interfaces by checking /sys/class/net and excluding virtual ones
for iface in /sys/class/net/*; do
  name=$(basename $iface)

  # Skip loopback and virtual interfaces (no device link = virtual)
  if [ ! -e "$iface/device" ]; then
    continue
  fi

  mac=$(cat $iface/address 2>/dev/null)
  ip=$(ip -4 addr show $name 2>/dev/null | awk '/inet / {print $2}' | cut -d/ -f1)

  printf "%-15s %-20s %s\n" "$name" "${mac:-no MAC}" "${ip:-no IP}"
done
EOF

chmod +x /tmp/$COMMAND_NAME

if mv /tmp/$COMMAND_NAME "$INSTALL_PATH" 2>/dev/null; then
  echo "✅ '$COMMAND_NAME' installed to $INSTALL_PATH"
else
  echo "⚠️  Permission denied. Trying with sudo..."
  if sudo mv /tmp/$COMMAND_NAME "$INSTALL_PATH"; then
    echo "✅ '$COMMAND_NAME' installed to $INSTALL_PATH"
  else
    echo "❌ Installation failed. Try running this script with sudo."
    exit 1
  fi
fi

echo "👉 Run it with: $COMMAND_NAME"
