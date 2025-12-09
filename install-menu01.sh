#!/bin/bash
# install-menu01.sh - Auto Install Script

echo "======================================"
echo "INSTALL MENU01 MONITORING SCRIPT"
echo "======================================"

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Script harus dijalankan sebagai root!"
    echo "Gunakan: sudo bash install-menu01.sh"
    exit 1
fi

# Update system
echo "[1] Update system packages..."
apt-get update -y

# Install dependencies
echo "[2] Install dependencies..."
apt-get install -y curl wget git iptables net-tools lsof

# Download script
echo "[3] Downloading menu01 script..."
curl -sSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/menu01-monitor.sh -o /usr/local/bin/menu01

# Set permissions
echo "[4] Setting permissions..."
chmod +x /usr/local/bin/menu01

# Create log directory
echo "[5] Creating log directory..."
mkdir -p /var/log/menu01_monitor

# Create systemd service (optional)
echo "[6] Creating system service..."
cat > /etc/systemd/system/menu01-monitor.service << EOF
[Unit]
Description=Menu01 Monitoring Service
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/menu01
Restart=always
User=root

[Install]
WantedBy=multi-user.target
EOF

# Create alias for easy access
echo "[7] Creating bash alias..."
echo "alias menu01='/usr/local/bin/menu01'" >> /root/.bashrc
source /root/.bashrc

# Create desktop entry (if needed)
echo "[8] Creating desktop entry..."
cat > /usr/share/applications/menu01.desktop << EOF
[Desktop Entry]
Name=Menu01 Monitor
Comment=Monitoring SSH, Vmess, Vless, Trojan
Exec=/usr/local/bin/menu01
Icon=utilities-terminal
Terminal=true
Type=Application
Categories=System;Monitor;
EOF

echo "======================================"
echo "INSTALLATION COMPLETE!"
echo "======================================"
echo ""
echo "Cara menjalankan:"
echo "1. Sebagai command: menu01"
echo "2. Atau: /usr/local/bin/menu01"
echo ""
echo "Untuk uninstall:"
echo "rm /usr/local/bin/menu01"
echo "rm -rf /var/log/menu01_monitor"
echo "======================================"