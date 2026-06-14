#!/bin/bash

COMMAND_NAME="netcards"
INSTALL_DIR="/usr/local/bin"
INSTALL_PATH="$INSTALL_DIR/$COMMAND_NAME"

cat > /tmp/$COMMAND_NAME << 'EOF'
#!/bin/bash

networksetup -listallhardwareports | grep -E "Hardware Port|Device:|Ethernet Address" | paste - - - | while IFS=$'\t' read port device mac; do
  iface=$(echo $device | awk '{print $2}')
  ip=$(ipconfig getifaddr $iface 2>/dev/null)
  printf "%-30s %-10s %-20s %s\n" "$(echo $port | cut -d: -f2- | xargs)" "$iface" "$(echo $mac | cut -d: -f2- | xargs)" "${ip:-no IP}"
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
