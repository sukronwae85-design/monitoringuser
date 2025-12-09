. ONE-LINE INSTALL COMMAND

Cukup jalankan satu baris ini di VPS Anda:
bash

bash <(curl -sSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/install-menu01.sh)

Atau jika belum ada install script di GitHub:
bash

# One-line install
sudo bash -c "$(curl -fsSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/menu01-monitor.sh | sed '1a #!/bin/bash' | tee /usr/local/bin/menu01)" && chmod +x /usr/local/bin/menu01

4. VERIFIKASI INSTALASI

Setelah install, verifikasi dengan:
bash

# Cek apakah script ada
ls -la /usr/local/bin/menu01

# Cek permission
file /usr/local/bin/menu01

# Cek dependencies
which curl iptables ss lsof

# Jalankan script
menu01

5. TROUBLESHOOTING

Jika ada masalah:
Problem: Permission denied
bash

# Beri permission
chmod +x /usr/local/bin/menu01

# Coba jalankan dengan bash
bash /usr/local/bin/menu01

Problem: Dependencies missing
bash

# Install semua dependencies
apt-get update
apt-get install -y curl iptables iproute2 lsof net-tools

Problem: Script tidak ditemukan
bash

# Cek PATH
echo $PATH

# Tambah ke PATH jika perlu
export PATH=$PATH:/usr/local/bin

6. UPDATE SCRIPT

Untuk update ke versi terbaru:
bash

# Update script
curl -sSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/menu01-monitor.sh -o /usr/local/bin/menu01
chmod +x /usr/local/bin/menu01

# Restart jika perlu
pkill -f menu01
menu01

7. CREATE SIMPLE INSTALL SCRIPT DI GITHUB

Tambahkan file install.sh di repository GitHub Anda:
bash

#!/bin/bash
# install.sh - Auto Installer for Menu01

RED='\033[0;31m'
GREEN='\033[0;32m'
NC='\033[0m'

echo -e "${GREEN}Menu01 Monitoring Installer${NC}"
echo "================================"

# Download main script
echo "Downloading menu01 script..."
wget -q https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/menu01-monitor.sh -O /tmp/menu01

# Move to bin
mv /tmp/menu01 /usr/local/bin/menu01
chmod +x /usr/local/bin/menu01

# Create config directory
mkdir -p /var/log/menu01_monitor

echo -e "${GREEN}Installation complete!${NC}"
echo "Run: menu01"

8. AUTO START ON BOOT (Optional)
bash

# Buat service untuk auto start
cat > /etc/systemd/system/menu01.service << EOF
[Unit]
Description=Menu01 Monitoring
After=network.target

[Service]
Type=simple
ExecStart=/usr/local/bin/menu01
Restart=on-failure
User=root

[Install]
WantedBy=multi-user.target
EOF

# Enable service
systemctl daemon-reload
systemctl enable menu01.service
systemctl start menu01.service

9. UNINSTALL SCRIPT
bash

# Hapus script
rm /usr/local/bin/menu01

# Hapus log directory
rm -rf /var/log/menu01_monitor

# Hapus service jika ada
systemctl stop menu01.service 2>/dev/null
systemctl disable menu01.service 2>/dev/null
rm /etc/systemd/system/menu01.service 2>/dev/null

# Hapus dari .bashrc
sed -i '/alias menu01/d' /root/.bashrc

KESIMPULAN

Cara termudah:
bash

# Login sebagai root
sudo -i

# Download dan install
curl -sSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/menu01-monitor.sh -o /usr/local/bin/menu01
chmod +x /usr/local/bin/menu01

# Jalankan
menu01

Atau buat auto-installer di GitHub:

   Buat file install.sh di repo

  Isi dengan script auto-install di atas

  User bisa install dengan:
    bash

bash <(curl -sSL https://raw.githubusercontent.com/sukronwae85-design/monitoringuser/main/install.sh)

Script Anda siap digunakan di VPS dengan satu command sederhana!
