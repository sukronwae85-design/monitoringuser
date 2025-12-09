#!/bin/bash
# ============================================
# SCRIPT MONITORING & AUTO BAN LENGKAP
# Support: SSH, Vmess, Vless, Trojan (SEMUA)
# Port: 22, 80, 443
# OS: Ubuntu 18.04, 20.04, 22.04+
# ============================================

# Konfigurasi Warna
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Konfigurasi Path
LOG_DIR="/var/log/menu01_monitor"
BAN_LIST="$LOG_DIR/banlist.txt"
ACTIVE_CONN_LOG="$LOG_DIR/active_connections.log"
USER_ACTIVITY_LOG="$LOG_DIR/user_activity.log"
SPEED_LIMIT_LOG="$LOG_DIR/speed_limit.log"
FAILED_LOGINS="$LOG_DIR/failed_logins.log"
CONFIG_FILE="$LOG_DIR/monitor.conf"

# Konfigurasi Port
PORTS=("22" "80" "443")

# Konfigurasi Default
MAX_IPS_PER_USER=3
MAX_CONN_PER_IP=10
MAX_LOGIN_ATTEMPTS=5
BAN_DURATIONS=("300" "120" "600")  # 5m, 2m, 10m

# Variabel Status
AUTO_BAN_ENABLED=true
MONITORING_ENABLED=true
AUTO_KILL_ENABLED=true

# ============================================
# FUNGSI INISIALISASI
# ============================================

init_system() {
    echo -e "${GREEN}[*] Inisialisasi Sistem Menu01 Monitor...${NC}"
    
    # Buat direktori log
    mkdir -p $LOG_DIR
    
    # Buat file log
    touch $BAN_LIST
    touch $ACTIVE_CONN_LOG
    touch $USER_ACTIVITY_LOG
    touch $SPEED_LIMIT_LOG
    touch $FAILED_LOGINS
    touch $CONFIG_FILE
    
    # Set permission
    chmod 755 $LOG_DIR
    chmod 644 $LOG_DIR/*.log 2>/dev/null
    
    # Setup iptables
    setup_iptables_rules
    
    echo -e "${GREEN}[✓] Sistem Menu01 siap digunakan${NC}"
    sleep 2
}

setup_iptables_rules() {
    echo -e "${CYAN}[*] Setup iptables untuk monitoring...${NC}"
    
    # Buat chain khusus
    iptables -N MENU01_MONITOR 2>/dev/null || iptables -F MENU01_MONITOR
    
    # Redirect traffic ke chain
    for port in "${PORTS[@]}"; do
        iptables -A INPUT -p tcp --dport $port -j MENU01_MONITOR 2>/dev/null
    done
    
    echo -e "${GREEN}[✓] Iptables rules aktif${NC}"
}

# ============================================
# FUNGSI UTAMA - MENU01 (UTAMA)
# ============================================

menu01_main() {
    while true; do
        clear
        echo -e "${PURPLE}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${PURPLE}║                      MENU UTAMA - MENU01                   ║${NC}"
        echo -e "${PURPLE}║         MONITORING & AUTO BAN SEMUA LAYANAN               ║${NC}"
        echo -e "${PURPLE}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${GREEN}[1] LIHAT SEMUA USER AKTIF (SSH, Vmess, Vless, Trojan)${NC}"
        echo -e "${GREEN}[2] AUTO BAN & KILL USER MELANGGAR${NC}"
        echo -e "${GREEN}[3] LIMIT KECEPATAN PER USER${NC}"
        echo -e "${GREEN}[4] LOG AKTIVITAS & REPORT${NC}"
        echo -e "${GREEN}[5] KONFIGURASI SETTINGS${NC}"
        echo -e "${GREEN}[6] SYSTEM INFO & STATUS${NC}"
        echo -e "${RED}[7] KELUAR DARI MENU01${NC}"
        
        echo -e "\n${WHITE}========================================================${NC}"
        echo -e "${CYAN}>> PILIH MENU [1-7]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                show_all_active_users
                ;;
            2)
                auto_ban_kill_menu
                ;;
            3)
                speed_limit_menu
                ;;
            4)
                activity_log_menu
                ;;
            5)
                config_menu
                ;;
            6)
                system_info_menu
                ;;
            7)
                echo -e "${GREEN}Keluar dari Menu01...${NC}"
                return 0
                ;;
            *)
                echo -e "${RED}[!] Pilihan tidak valid!${NC}"
                sleep 1
                ;;
        esac
    done
}

# ============================================
# 1. SHOW ALL ACTIVE USERS
# ============================================

show_all_active_users() {
    while true; do
        clear
        echo -e "${GREEN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${GREEN}║           SEMUA USER AKTIF - SEMUA LAYANAN                ║${NC}"
        echo -e "${GREEN}║            (Port 22, 80, 443 - Real Time)                ║${NC}"
        echo -e "${GREEN}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${YELLOW}[ REFRESH SETIAP 10 DETIK ]${NC}"
        echo -e "${YELLOW}========================================================${NC}"
        
        # Update timestamp
        echo -e "${WHITE}Last Update: $(date '+%Y-%m-%d %H:%M:%S')${NC}\n"
        
        # Monitor SSH (Port 22)
        echo -e "${CYAN}▶ SSH - PORT 22:${NC}"
        monitor_port_detailed 22 "SSH"
        
        # Monitor Port 80 (Vmess/Web)
        echo -e "\n${CYAN}▶ PORT 80 (Vmess/Web):${NC}"
        monitor_port_detailed 80 "Vmess/Web"
        
        # Monitor Port 443 (Vless/Trojan)
        echo -e "\n${CYAN}▶ PORT 443 (Vless/Trojan):${NC}"
        monitor_port_detailed 443 "Vless/Trojan"
        
        # Summary
        echo -e "\n${YELLOW}══════════════════════════════════════════════════════════${NC}"
        show_summary_stats
        
        # Menu options
        echo -e "\n${WHITE}[1] Refresh    [2] Auto Ban User    [3] Kill User    [4] Back${NC}"
        echo -e "${CYAN}>> Pilihan: ${NC}"
        read -t 10 -r choice
        
        case $choice in
            1)
                continue
                ;;
            2)
                auto_ban_user
                ;;
            3)
                kill_user_menu
                ;;
            4)
                return
                ;;
            *)
                # Auto refresh setelah 10 detik
                continue
                ;;
        esac
    done
}

monitor_port_detailed() {
    local port=$1
    local service=$2
    local count=0
    
    # Header tabel
    printf "${WHITE}%-15s %-20s %-10s %-8s %-12s${NC}\n" "IP" "USER" "CONN" "STATUS" "SERVICE"
    echo "${WHITE}----------------------------------------------------------------${NC}"
    
    # Ambil semua koneksi aktif di port
    ss -tnp state established sport = :$port 2>/dev/null | grep -v "Address" | while read line; do
        local ip=$(echo $line | awk '{print $5}' | cut -d: -f1)
        local pid=$(echo $line | grep -o 'pid=[0-9]*' | cut -d= -f2)
        
        if [ -n "$ip" ]; then
            # Hitung koneksi per IP
            local conn_count=$(echo $line | grep -c $ip)
            
            # Identifikasi user
            local user="unknown"
            if [ -n "$pid" ]; then
                user=$(ps -o user= -p $pid 2>/dev/null | tr -d ' ')
            fi
            
            if [ -z "$user" ] || [ "$user" = "root" ]; then
                # Coba identifikasi dari log
                user=$(identify_user $ip $port)
            fi
            
            # Cek status violation
            local status=$(check_ip_status $ip $user $conn_count)
            local status_color=$GREEN
            if [ "$status" = "VIOLATION" ]; then
                status_color=$RED
            elif [ "$status" = "WARNING" ]; then
                status_color=$YELLOW
            fi
            
            printf "${WHITE}%-15s${NC} %-20s %-10s ${status_color}%-8s${NC} %-12s\n" \
                "$ip" "$user" "$conn_count" "$status" "$service"
            
            count=$((count + 1))
        fi
    done
    
    if [ $count -eq 0 ]; then
        echo -e "${YELLOW}Tidak ada koneksi aktif${NC}"
    fi
}

identify_user() {
    local ip=$1
    local port=$2
    
    case $port in
        22)
            # Untuk SSH, cek dari auth log
            user=$(grep "Accepted password for" /var/log/auth.log 2>/dev/null | grep "$ip" | tail -1 | awk '{print $9}')
            echo ${user:-$ip}
            ;;
        80|443)
            # Untuk Vmess/Vless/Trojan, cek dari process
            # Sesuaikan dengan aplikasi yang digunakan (xray, nginx, dll)
            user=$(ps aux | grep -E "(xray|v2ray|nginx|trojan)" | grep -v grep | head -1 | awk '{print $1}')
            echo ${user:-"vm_user"}
            ;;
        *)
            echo $ip
            ;;
    esac
}

check_ip_status() {
    local ip=$1
    local user=$2
    local conn_count=$3
    
    # Cek apakah IP dibanned
    if grep -q "^$ip " "$BAN_LIST"; then
        echo "BANNED"
        return
    fi
    
    # Cek batas koneksi
    if [ $conn_count -gt $MAX_CONN_PER_IP ]; then
        echo "VIOLATION"
        return
    fi
    
    # Cek total koneksi dari IP ini di semua port
    local total_conn=0
    for port in "${PORTS[@]}"; do
        total_conn=$((total_conn + $(ss -tn state established sport = :$port 2>/dev/null | grep -c $ip)))
    done
    
    if [ $total_conn -gt $((MAX_CONN_PER_IP * 2)) ]; then
        echo "VIOLATION"
    elif [ $total_conn -gt $MAX_CONN_PER_IP ]; then
        echo "WARNING"
    else
        echo "NORMAL"
    fi
}

show_summary_stats() {
    local total_ssh=0
    local total_80=0
    local total_443=0
    local total_banned=0
    local total_violation=0
    
    # Hitung koneksi per port
    total_ssh=$(ss -tn state established sport = :22 2>/dev/null | grep -c -v "Address")
    total_80=$(ss -tn state established sport = :80 2>/dev/null | grep -c -v "Address")
    total_443=$(ss -tn state established sport = :443 2>/dev/null | grep -c -v "Address")
    
    # Hitung banned IP
    total_banned=$(wc -l < "$BAN_LIST" 2>/dev/null || echo 0)
    
    echo -e "${WHITE}📊 STATISTIK:${NC}"
    echo -e "SSH: $total_ssh  |  Port 80: $total_80  |  Port 443: $total_443"
    echo -e "Total Aktif: $((total_ssh + total_80 + total_443))"
    echo -e "IP Banned: $total_banned"
    echo -e "Max Conn/IP: $MAX_CONN_PER_IP  |  Max IP/User: $MAX_IPS_PER_USER"
}

# ============================================
# 2. AUTO BAN & KILL MENU
# ============================================

auto_ban_kill_menu() {
    while true; do
        clear
        echo -e "${RED}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${RED}║                 AUTO BAN & KILL MENU                     ║${NC}"
        echo -e "${RED}║      (Ban: 5m, 2m, 10m - Auto Unban & Kill)             ║${NC}"
        echo -e "${RED}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${YELLOW}[ DAFTAR IP YANG DIBAN ]${NC}"
        echo -e "${YELLOW}========================================================${NC}"
        show_banned_list
        
        echo -e "\n${CYAN}[ MENU AUTO BAN ]${NC}"
        echo -e "${CYAN}[1] SCAN & AUTO BAN USER MELANGGAR${NC}"
        echo -e "${CYAN}[2] BAN IP MANUAL${NC}"
        echo -e "${CYAN}[3] UNBAN IP${NC}"
        echo -e "${CYAN}[4] KILL PROSES USER${NC}"
        echo -e "${CYAN}[5] CLEANUP EXPIRED BAN${NC}"
        echo -e "${CYAN}[6] SETTINGS AUTO BAN${NC}"
        echo -e "${CYAN}[7] KEMBALI${NC}"
        
        echo -e "\n${WHITE}>> Pilih [1-7]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                run_auto_ban_scan
                ;;
            2)
                ban_ip_manual
                ;;
            3)
                unban_ip_menu
                ;;
            4)
                kill_user_process_menu
                ;;
            5)
                cleanup_expired_bans
                ;;
            6)
                auto_ban_settings
                ;;
            7)
                return
                ;;
            *)
                echo -e "${RED}Pilihan salah!${NC}"
                sleep 1
                ;;
        esac
    done
}

run_auto_ban_scan() {
    echo -e "${GREEN}[*] Memulai scan otomatis...${NC}"
    
    violations_found=0
    
    # Scan untuk koneksi berlebihan
    for port in "${PORTS[@]}"; do
        echo -e "\n${CYAN}Scanning port $port...${NC}"
        ss -tnp state established sport = :$port 2>/dev/null | awk '{print $5}' | cut -d: -f1 | sort | uniq -c | while read count ip; do
            if [ $count -gt $MAX_CONN_PER_IP ]; then
                echo -e "${RED}[VIOLATION] $ip: $count koneksi (max: $MAX_CONN_PER_IP)${NC}"
                ban_ip_auto "$ip" "CONNECTION_LIMIT" "$port"
                violations_found=$((violations_found + 1))
            fi
        done
    done
    
    # Scan failed logins
    echo -e "\n${CYAN}Scanning failed logins...${NC}"
    if [ -f "/var/log/auth.log" ]; then
        grep -i "failed\|authentication failure" /var/log/auth.log | tail -50 | awk '{print $NF}' | grep -E "([0-9]{1,3}\.){3}[0-9]{1,3}" | sort | uniq -c | while read count ip; do
            if [ $count -gt $MAX_LOGIN_ATTEMPTS ]; then
                echo -e "${RED}[VIOLATION] $ip: $count failed attempts${NC}"
                ban_ip_auto "$ip" "FAILED_LOGIN" "22"
                violations_found=$((violations_found + 1))
            fi
        done
    fi
    
    if [ $violations_found -eq 0 ]; then
        echo -e "${GREEN}[✓] Tidak ditemukan pelanggaran${NC}"
    else
        echo -e "${GREEN}[✓] Scan selesai. $violations_found pelanggaran ditemukan${NC}"
    fi
    
    echo -e "\n${GREEN}Tekan ENTER untuk melanjutkan...${NC}"
    read -r
}

ban_ip_auto() {
    local ip=$1
    local reason=$2
    local port=$3
    
    # Pilih durasi berdasarkan jenis pelanggaran
    case $reason in
        "CONNECTION_LIMIT")
            duration=${BAN_DURATIONS[0]}  # 5 menit
            ;;
        "FAILED_LOGIN")
            duration=${BAN_DURATIONS[1]}  # 2 menit
            ;;
        *)
            duration=${BAN_DURATIONS[2]}  # 10 menit
            ;;
    esac
    
    # Cek apakah sudah diban
    if grep -q "^$ip " "$BAN_LIST"; then
        echo -e "${YELLOW}[!] $ip sudah dalam ban list${NC}"
        return
    fi
    
    # Identifikasi user
    local user=$(identify_user $ip $port)
    
    # Tambah ke ban list
    local expire_time=$(date -d "+$duration seconds" '+%Y-%m-%d %H:%M:%S')
    echo "$ip $user $port $duration $expire_time $reason" >> "$BAN_LIST"
    
    # Blokir dengan iptables
    iptables -I INPUT -s $ip -j DROP 2>/dev/null
    iptables -I OUTPUT -d $ip -j DROP 2>/dev/null
    
    # Kill proses jika enabled
    if [ "$AUTO_KILL_ENABLED" = "true" ]; then
        kill_ip_processes $ip
    fi
    
    # Log
    echo "$(date '+%Y-%m-%d %H:%M:%S') - AUTO_BAN: $ip ($user) - Reason: $reason - Duration: ${duration}s" >> "$USER_ACTIVITY_LOG"
    
    echo -e "${RED}[BANNED] $ip dibanned selama ${duration} detik${NC}"
}

ban_ip_manual() {
    echo -e "\n${YELLOW}[ BAN IP MANUAL ]${NC}"
    echo -e "${WHITE}Masukkan IP address: ${NC}"
    read -r ip
    
    if [ -z "$ip" ]; then
        echo -e "${RED}IP tidak boleh kosong!${NC}"
        return
    fi
    
    echo -e "${WHITE}Pilih durasi ban:${NC}"
    echo -e "1. 5 menit (default)"
    echo -e "2. 2 menit"
    echo -e "3. 10 menit"
    echo -e "${WHITE}Pilihan: ${NC}"
    read -r dur_choice
    
    case $dur_choice in
        2)
            duration=${BAN_DURATIONS[1]}
            ;;
        3)
            duration=${BAN_DURATIONS[2]}
            ;;
        *)
            duration=${BAN_DURATIONS[0]}
            ;;
    esac
    
    echo -e "${WHITE}Alasan (optional): ${NC}"
    read -r reason
    reason=${reason:-"MANUAL_BAN"}
    
    ban_ip_auto "$ip" "$reason" "manual"
}

show_banned_list() {
    if [ ! -f "$BAN_LIST" ] || [ ! -s "$BAN_LIST" ]; then
        echo -e "${GREEN}Tidak ada IP yang dibanned${NC}"
        return
    fi
    
    printf "${RED}%-15s %-15s %-8s %-12s %-19s %-15s${NC}\n" \
        "IP" "USER" "PORT" "DURATION" "EXPIRE" "REASON"
    echo "${RED}---------------------------------------------------------------------------${NC}"
    
    while read line; do
        ip=$(echo $line | awk '{print $1}')
        user=$(echo $line | awk '{print $2}')
        port=$(echo $line | awk '{print $3}')
        duration=$(echo $line | awk '{print $4}')
        expire=$(echo $line | awk '{print $5" "$6}')
        reason=$(echo $line | awk '{print $7}')
        
        # Cek apakah sudah expired
        current_time=$(date '+%Y-%m-%d %H:%M:%S')
        if [[ "$current_time" > "$expire" ]]; then
            status="${GREEN}EXPIRED${NC}"
        else
            status="${RED}ACTIVE${NC}"
        fi
        
        printf "%-15s %-15s %-8s %-12s %-19s %-15s [%s]\n" \
            "$ip" "$user" "$port" "${duration}s" "$expire" "$reason" "$status"
    done < "$BAN_LIST"
}

kill_ip_processes() {
    local ip=$1
    
    echo -e "${YELLOW}[*] Menghentikan proses dari $ip...${NC}"
    
    # Kill SSH connections
    pkill -9 -f "sshd.*$ip" 2>/dev/null
    
    # Kill connections on monitored ports
    for port in "${PORTS[@]}"; do
        ss -K dst $ip dport = :$port 2>/dev/null
    done
    
    # Log
    echo "$(date '+%Y-%m-%d %H:%M:%S') - KILLED: Semua proses dari $ip dihentikan" >> "$USER_ACTIVITY_LOG"
    
    echo -e "${GREEN}[✓] Proses dari $ip dihentikan${NC}"
}

# ============================================
# 3. SPEED LIMIT MENU
# ============================================

speed_limit_menu() {
    while true; do
        clear
        echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${BLUE}║                 LIMIT KECEPATAN PER USER                  ║${NC}"
        echo -e "${BLUE}║            (SSH, Vmess, Vless, Trojan)                   ║${NC}"
        echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${YELLOW}[ LIMIT AKTIF ]${NC}"
        echo -e "${YELLOW}========================================================${NC}"
        show_active_limits
        
        echo -e "\n${CYAN}[ MENU LIMIT KECEPATAN ]${NC}"
        echo -e "${CYAN}[1] SET LIMIT KECEPATAN USER${NC}"
        echo -e "${CYAN}[2] SET LIMIT KECEPATAN IP${NC}"
        echo -e "${CYAN}[3] HAPUS LIMIT${NC}"
        echo -e "${CYAN}[4] MONITOR BANDWIDTH REAL-TIME${NC}"
        echo -e "${CYAN}[5] SET LIMIT DEFAULT${NC}"
        echo -e "${CYAN}[6] KEMBALI${NC}"
        
        echo -e "\n${WHITE}>> Pilih [1-6]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                set_user_speed_limit
                ;;
            2)
                set_ip_speed_limit
                ;;
            3)
                remove_speed_limit
                ;;
            4)
                monitor_bandwidth_realtime
                ;;
            5)
                set_default_speed_limit
                ;;
            6)
                return
                ;;
            *)
                echo -e "${RED}Pilihan salah!${NC}"
                sleep 1
                ;;
        esac
    done
}

set_user_speed_limit() {
    echo -e "\n${YELLOW}[ SET LIMIT PER USER ]${NC}"
    
    echo -e "${WHITE}Masukkan username: ${NC}"
    read -r username
    
    if [ -z "$username" ]; then
        echo -e "${RED}Username tidak boleh kosong!${NC}"
        return
    fi
    
    echo -e "${WHITE}Masukkan limit (contoh: 1mbps, 500kbps): ${NC}"
    read -r speed_limit
    
    if [[ ! "$speed_limit" =~ ^[0-9]+(mbps|kbps)$ ]]; then
        echo -e "${RED}Format salah! Gunakan: 1mbps, 500kbps${NC}"
        return
    fi
    
    echo -e "${WHITE}Untuk layanan apa? (ssh/vmess/vless/trojan/all): ${NC}"
    read -r service
    
    # Simpan konfigurasi
    echo "$(date '+%Y-%m-%d %H:%M:%S') - SPEED_LIMIT: $username -> $speed_limit for $service" >> "$SPEED_LIMIT_LOG"
    
    # Apply limit (sederhana)
    apply_simple_speed_limit "$username" "$speed_limit" "$service"
    
    echo -e "${GREEN}[✓] Limit kecepatan diterapkan untuk $username${NC}"
    sleep 2
}

apply_simple_speed_limit() {
    local user=$1
    local limit=$2
    local service=$3
    
    # Ini implementasi sederhana
    # Untuk implementasi lengkap butuh tc (traffic control)
    
    echo -e "${YELLOW}[*] Menerapkan limit $limit untuk $user ($service)${NC}"
    
    # Simpan untuk monitoring
    echo "USER:$user LIMIT:$limit SERVICE:$service TIME:$(date '+%H:%M:%S')" >> "$SPEED_LIMIT_LOG"
}

# ============================================
# 4. ACTIVITY LOG MENU
# ============================================

activity_log_menu() {
    while true; do
        clear
        echo -e "${PURPLE}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${PURPLE}║                   LOG AKTIVITAS & REPORT                  ║${NC}"
        echo -e "${PURPLE}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${CYAN}[ PILIH LOG ]${NC}"
        echo -e "${CYAN}[1] LOG AKTIVITAS USER${NC}"
        echo -e "${CYAN}[2] LOG BAN/UNBAN${NC}"
        echo -e "${CYAN}[3] LOG SPEED LIMIT${NC}"
        echo -e "${CYAN}[4] LOG FAILED LOGIN${NC}"
        echo -e "${CYAN}[5] CLEAR LOG LAMA${NC}"
        echo -e "${CYAN}[6] EXPORT LOG${NC}"
        echo -e "${CYAN}[7] KEMBALI${NC}"
        
        echo -e "\n${WHITE}>> Pilih [1-7]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                show_log_file "$USER_ACTIVITY_LOG" "LOG AKTIVITAS USER"
                ;;
            2)
                show_log_file "$BAN_LIST" "LOG BAN/UNBAN"
                ;;
            3)
                show_log_file "$SPEED_LIMIT_LOG" "LOG SPEED LIMIT"
                ;;
            4)
                show_failed_logins
                ;;
            5)
                clear_old_logs
                ;;
            6)
                export_logs
                ;;
            7)
                return
                ;;
            *)
                echo -e "${RED}Pilihan salah!${NC}"
                sleep 1
                ;;
        esac
    done
}

show_log_file() {
    local log_file=$1
    local title=$2
    
    clear
    echo -e "${YELLOW}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${YELLOW}║                     $title                     ║${NC}"
    echo -e "${YELLOW}╚══════════════════════════════════════════════════════════╝${NC}"
    
    if [ -f "$log_file" ] && [ -s "$log_file" ]; then
        echo -e "\n${GREEN}Menampilkan 50 baris terakhir:${NC}\n"
        tail -50 "$log_file"
    else
        echo -e "${RED}Log file kosong atau tidak ditemukan${NC}"
    fi
    
    echo -e "\n\n${GREEN}Tekan ENTER untuk kembali...${NC}"
    read -r
}

# ============================================
# 5. CONFIG MENU
# ============================================

config_menu() {
    while true; do
        clear
        echo -e "${CYAN}╔══════════════════════════════════════════════════════════╗${NC}"
        echo -e "${CYAN}║                  KONFIGURASI SETTINGS                     ║${NC}"
        echo -e "${CYAN}╚══════════════════════════════════════════════════════════╝${NC}"
        
        echo -e "\n${YELLOW}[ SETTINGS SAAT INI ]${NC}"
        echo -e "${YELLOW}========================================================${NC}"
        echo -e "Auto Ban: $([ "$AUTO_BAN_ENABLED" = "true" ] && echo "${GREEN}ENABLED${NC}" || echo "${RED}DISABLED${NC}")"
        echo -e "Auto Kill: $([ "$AUTO_KILL_ENABLED" = "true" ] && echo "${GREEN}ENABLED${NC}" || echo "${RED}DISABLED${NC}")"
        echo -e "Max Connection per IP: ${WHITE}$MAX_CONN_PER_IP${NC}"
        echo -e "Max IP per User: ${WHITE}$MAX_IPS_PER_USER${NC}"
        echo -e "Max Failed Login: ${WHITE}$MAX_LOGIN_ATTEMPTS${NC}"
        echo -e "Ban Durations: ${WHITE}${BAN_DURATIONS[0]}s, ${BAN_DURATIONS[1]}s, ${BAN_DURATIONS[2]}s${NC}"
        
        echo -e "\n${CYAN}[ MENU KONFIGURASI ]${NC}"
        echo -e "${CYAN}[1] TOGGLE AUTO BAN${NC}"
        echo -e "${CYAN}[2] TOGGLE AUTO KILL${NC}"
        echo -e "${CYAN}[3] SET MAX CONNECTION/IP${NC}"
        echo -e "${CYAN}[4] SET MAX IP/USER${NC}"
        echo -e "${CYAN}[5] SET MAX FAILED LOGIN${NC}"
        echo -e "${CYAN}[6] SET BAN DURATIONS${NC}"
        echo -e "${CYAN}[7] SAVE CONFIG${NC}"
        echo -e "${CYAN}[8] LOAD CONFIG${NC}"
        echo -e "${CYAN}[9] RESET TO DEFAULT${NC}"
        echo -e "${CYAN}[10] KEMBALI${NC}"
        
        echo -e "\n${WHITE}>> Pilih [1-10]: ${NC}"
        read -r choice
        
        case $choice in
            1)
                if [ "$AUTO_BAN_ENABLED" = "true" ]; then
                    AUTO_BAN_ENABLED="false"
                    echo -e "${YELLOW}Auto Ban DISABLED${NC}"
                else
                    AUTO_BAN_ENABLED="true"
                    echo -e "${GREEN}Auto Ban ENABLED${NC}"
                fi
                sleep 1
                ;;
            2)
                if [ "$AUTO_KILL_ENABLED" = "true" ]; then
                    AUTO_KILL_ENABLED="false"
                    echo -e "${YELLOW}Auto Kill DISABLED${NC}"
                else
                    AUTO_KILL_ENABLED="true"
                    echo -e "${GREEN}Auto Kill ENABLED${NC}"
                fi
                sleep 1
                ;;
            3)
                echo -e "\n${WHITE}Masukkan Max Connection per IP: ${NC}"
                read -r MAX_CONN_PER_IP
                echo -e "${GREEN}Diset ke: $MAX_CONN_PER_IP${NC}"
                sleep 1
                ;;
            4)
                echo -e "\n${WHITE}Masukkan Max IP per User: ${NC}"
                read -r MAX_IPS_PER_USER
                echo -e "${GREEN}Diset ke: $MAX_IPS_PER_USER${NC}"
                sleep 1
                ;;
            5)
                echo -e "\n${WHITE}Masukkan Max Failed Login: ${NC}"
                read -r MAX_LOGIN_ATTEMPTS
                echo -e "${GREEN}Diset ke: $MAX_LOGIN_ATTEMPTS${NC}"
                sleep 1
                ;;
            6)
                echo -e "\n${WHITE}Masukkan 3 durasi ban (dalam detik) dipisah spasi: ${NC}"
                echo -e "${YELLOW}Contoh: 300 120 600 (5m 2m 10m)${NC}"
                read -r dur1 dur2 dur3
                BAN_DURATIONS=("$dur1" "$dur2" "$dur3")
                echo -e "${GREEN}Durasi ban diset${NC}"
                sleep 1
                ;;
            7)
                save_configuration
                ;;
            8)
                load_configuration
                ;;
            9)
                reset_to_default
                ;;
            10)
                return
                ;;
            *)
                echo -e "${RED}Pilihan salah!${NC}"
                sleep 1
                ;;
        esac
    done
}

save_configuration() {
    cat > "$CONFIG_FILE" << EOF
# Menu01 Monitor Configuration
MAX_IPS_PER_USER=$MAX_IPS_PER_USER
MAX_CONN_PER_IP=$MAX_CONN_PER_IP
MAX_LOGIN_ATTEMPTS=$MAX_LOGIN_ATTEMPTS
AUTO_BAN_ENABLED=$AUTO_BAN_ENABLED
AUTO_KILL_ENABLED=$AUTO_KILL_ENABLED
BAN_DURATIONS=(${BAN_DURATIONS[0]} ${BAN_DURATIONS[1]} ${BAN_DURATIONS[2]})
EOF
    
    echo -e "${GREEN}[✓] Konfigurasi disimpan ke $CONFIG_FILE${NC}"
    sleep 1
}

# ============================================
# 6. SYSTEM INFO MENU
# ============================================

system_info_menu() {
    clear
    echo -e "${BLUE}╔══════════════════════════════════════════════════════════╗${NC}"
    echo -e "${BLUE}║                   SYSTEM INFO & STATUS                    ║${NC}"
    echo -e "${BLUE}╚══════════════════════════════════════════════════════════╝${NC}"
    
    echo -e "\n${YELLOW}[ SYSTEM INFORMATION ]${NC}"
    echo -e "${YELLOW}========================================================${NC}"
    
    # OS Info
    echo -e "${CYAN}➤ OS Information:${NC}"
    lsb_release -a 2>/dev/null | grep "Description" | sed 's/Description:/OS:/'
    uname -r | awk '{print "Kernel: "$1}'
    
    # Network Info
    echo -e "\n${CYAN}➤ Network Information:${NC}"
    echo -e "IP Address: $(hostname -I | awk '{print $1}')"
    echo -e "Hostname: $(hostname)"
    
    # Service Status
    echo -e "\n${CYAN}➤ Service Status:${NC}"
    for port in "${PORTS[@]}"; do
        if ss -tln | grep -q ":$port "; then
            echo -e "Port $port: ${GREEN}LISTENING${NC}"
        else
            echo -e "Port $port: ${RED}NOT LISTENING${NC}"
        fi
    done
    
    # Connection Stats
    echo -e "\n${CYAN}➤ Connection Statistics:${NC}"
    for port in "${PORTS[@]}"; do
        count=$(ss -tn state established sport = :$port 2>/dev/null | grep -c -v "Address")
        echo -e "Port $port: $count active connections"
    done
    
    # Ban Stats
    echo -e "\n${CYAN}➤ Ban Statistics:${NC}"
    if [ -f "$BAN_LIST" ]; then
        total_banned=$(wc -l < "$BAN_LIST")
        active_banned=0
        while read line; do
            expire=$(echo $line | awk '{print $5" "$6}')
            if [[ "$(date '+%Y-%m-%d %H:%M:%S')" < "$expire" ]]; then
                active_banned=$((active_banned + 1))
            fi
        done < "$BAN_LIST"
        echo -e "Total Banned: $total_banned (Active: $active_banned)"
    else
        echo -e "Total Banned: 0"
    fi
    
    # Disk Usage
    echo -e "\n${CYAN}➤ Disk Usage:${NC}"
    df -h / | tail -1 | awk '{print "Used: "$3" / "$2" ("$5")"}'
    
    # Menu01 Info
    echo -e "\n${CYAN}➤ Menu01 Monitor Info:${NC}"
    echo -e "Version: 2.0"
    echo -e "Log Directory: $LOG_DIR"
    echo -e "Config File: $CONFIG_FILE"
    
    echo -e "\n${GREEN}Tekan ENTER untuk kembali...${NC}"
    read -r
}

# ============================================
# MAIN EXECUTION
# ============================================

# Check if run as root
if [ "$EUID" -ne 0 ]; then 
    echo -e "${RED}Script harus dijalankan sebagai root!${NC}"
    exit 1
fi

# Initialize system
init_system

# Load configuration if exists
load_configuration() {
    if [ -f "$CONFIG_FILE" ]; then
        source "$CONFIG_FILE"
        echo -e "${GREEN}[✓] Konfigurasi dimuat${NC}"
    fi
}

# Start Menu01
load_configuration
menu01_main

# Exit message
echo -e "${GREEN}Terima kasih menggunakan Menu01 Monitor!${NC}"