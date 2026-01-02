#!/data/data/com.termux/files/usr/bin/bash

LOG_DIR="/sdcard/NetSecLogs"
mkdir -p "$LOG_DIR"

RED="\033[1;31m"
GREEN="\033[1;32m"
YELLOW="\033[1;33m"
BLUE="\033[1;34m"
RESET="\033[0m"

tool_log() {
    echo "🔎 Output saved to: $LOG_DIR/$1.log"
}

header() {
    clear
    echo -e "${BLUE}==============================================="
    echo -e "     ADVANCED TERMUX NETWORK SECURITY TOOLKIT"
    echo -e "==============================================="
    echo -e "${RESET}"
}

check_installed() {
    if command -v "$1" >/dev/null 2>&1; then
        echo -e "${GREEN}✔ $1 installed${RESET}"
    else
        echo -e "${RED}✘ $1 not installed${RESET}"
    fi
}

while true; do
    header
    echo -e "${YELLOW}Checking installed tools...${RESET}"
    echo ""

    tools=(nmap tcpdump tshark nc traceroute mtr dig whois openssl curl wget hydra sqlmap whatweb wafw00f builtwith)
    for t in "${tools[@]}"; do
        check_installed "$t"
    done

    echo ""
    echo -e "${BLUE}=============== MAIN MENU ===============${RESET}"
    echo "1) Nmap – Scan Network"
    echo "2) Tcpdump – Capture Packets"
    echo "3) Tshark – Analyze Packets"
    echo "4) Netcat – Port Testing"
    echo "5) Traceroute"
    echo "6) MTR – Trace + Ping"
    echo "7) DNS Tools – dig/nslookup"
    echo "8) Whois – Domain Lookup"
    echo "9) OpenSSL – Check SSL/TLS"
    echo "10) Curl – API/Web Test"
    echo "11) Wget – Website Fetch"
    echo "12) Hydra – Password Audit (Legal Use Only)"
    echo "13) SQLMap – DB Scan (Legal Use Only)"
    echo "14) WhatWeb – Web Fingerprint"
    echo "15) Wafw00f – Firewall Detection"
    echo "16) BuiltWith – Tech Scanner"
    echo "17) Update Toolkit"
    echo "18) Help"
    echo "0) Exit"
    echo ""
    
    read -p "Select an option: " choice

    case $choice in
        1)
            read -p "Target IP/Domain: " target
            nmap -A -v "$target" | tee "$LOG_DIR/nmap_$target.log"
            tool_log "nmap_$target"
            read -p "Press Enter..."
            ;;
        2)
            read -p "Interface (default:any): " iface
            iface="${iface:-any}"
            tcpdump -i "$iface" | tee "$LOG_DIR/tcpdump_$iface.log"
            tool_log "tcpdump_$iface"
            ;;
        3)
            read -p "Optional filter: " filter
            tshark $filter | tee "$LOG_DIR/tshark.log"
            tool_log "tshark"
            ;;
        4)
            read -p "Host: " host
            read -p "Port: " port
            nc -v "$host" "$port" | tee "$LOG_DIR/netcat_$host_$port.log"
            tool_log "netcat_$host_$port"
            read -p "Press Enter..."
            ;;
        5)
            read -p "Target: " target
            traceroute "$target" | tee "$LOG_DIR/traceroute_$target.log"
            tool_log "traceroute_$target"
            read -p "Press Enter..."
            ;;
        6)
            read -p "Target: " target
            mtr "$target" | tee "$LOG_DIR/mtr_$target.log"
            tool_log "mtr_$target"
            ;;
        7)
            read -p "Domain: " domain
            dig "$domain" ANY | tee "$LOG_DIR/dns_$domain.log"
            tool_log "dns_$domain"
            read -p "Press Enter..."
            ;;
        8)
            read -p "Domain: " domain
            whois "$domain" | tee "$LOG_DIR/whois_$domain.log"
            tool_log "whois_$domain"
            read -p "Press Enter..."
            ;;
        9)
            read -p "Host (example.com:443): " host
            openssl s_client -connect "$host" | tee "$LOG_DIR/openssl_${host}.log"
            tool_log "openssl_${host}"
            read -p "Press Enter..."
            ;;
        10)
            read -p "URL: " url
            curl -I "$url" | tee "$LOG_DIR/curl_$url.log"
            tool_log "curl_$url"
            read -p "Press Enter..."
            ;;
        11)
            read -p "URL: " url
            wget "$url" -O /dev/null | tee "$LOG_DIR/wget_$url.log"
            tool_log "wget_$url"
            read -p "Press Enter..."
            ;;
        12)
            echo "⚠ USE ONLY ON SYSTEMS YOU OWN"
            read -p "Host: " host
            read -p "Service (ssh/ftp/etc): " service
            read -p "Username: " user
            read -p "Wordlist path: " wordlist
            hydra -l "$user" -P "$wordlist" "$host" "$service" | tee "$LOG_DIR/hydra_$host.log"
            tool_log "hydra_$host"
            read -p "Press Enter..."
            ;;
        13)
            echo "⚠ USE ONLY ON SYSTEMS YOU OWN"
            read -p "URL: " url
            sqlmap -u "$url" --batch | tee "$LOG_DIR/sqlmap_$url.log"
            tool_log "sqlmap_$url"
            read -p "Press Enter..."
            ;;
        14)
            read -p "Website: " url
            whatweb "$url" | tee "$LOG_DIR/whatweb_$url.log"
            tool_log "whatweb_$url"
            read -p "Press Enter..."
            ;;
        15)
            read -p "Website: " url
            wafw00f "$url" | tee "$LOG_DIR/wafw00f_$url.log"
            tool_log "wafw00f_$url"
            read -p "Press Enter..."
            ;;
        16)
            read -p "Website: " url
            builtwith "$url" | tee "$LOG_DIR/builtwith_$url.log"
            tool_log "builtwith_$url"
            read -p "Press Enter..."
            ;;
        17)
            echo "Updating..."
            pkg update && pkg upgrade -y
            pip install --upgrade pip wafw00f whatweb builtwith
            read -p "Done! Press Enter..."
            ;;
        18)
            echo "
This toolkit includes ONLY SAFE legal tools:
- No exploits
- No malware
- No illegal hacking functions

Use this toolkit ONLY on systems you own.
"
            read -p "Press Enter..."
            ;;
        0)
            exit 0
            ;;
        *)
            echo -e "${RED}Invalid choice!${RESET}"
            sleep 1
            ;;
    esac
done
