#!/data/data/com.termux/files/usr/bin/bash

# Safe Termux Network Security Toolkit
# ONLY for auditing your own systems.

while true; do
    clear
    echo "========================================="
    echo "     SAFE NETWORK SECURITY TOOLKIT"
    echo "        Termux All-In-One Tool"
    echo "========================================="
    echo ""
    echo "1) Nmap – Network Scanner"
    echo "2) Tcpdump – Packet Capture"
    echo "3) Tshark – Packet Analysis"
    echo "4) Netcat – Port Testing"
    echo "5) Traceroute"
    echo "6) MTR – Trace + Ping"
    echo "7) Dig / NSLookup – DNS Tools"
    echo "8) Whois – Domain Info"
    echo "9) OpenSSL – SSL/TLS Testing"
    echo "10) Curl – Web/API Testing"
    echo "11) Wget – Web Fetching"
    echo "12) Hydra – Password Audit (legal use ONLY)"
    echo "13) SQLMap – DB Vulnerability Audit (legal use ONLY)"
    echo "14) WhatWeb – Web Fingerprinting"
    echo "15) Wafw00f – WAF Detection"
    echo "16) BuiltWith – Web Tech Scanner"
    echo "0) Exit"
    echo ""
    read -p "Choose a tool: " choice

    case $choice in
        1)
            read -p "Enter target (IP/domain): " target
            nmap -A -v $target
            read -p "Press Enter to continue..."
            ;;
        2)
            read -p "Enter interface (default: any): " iface
            iface=${iface:-any}
            tcpdump -i $iface
            ;;
        3)
            read -p "Enter capture filter (optional): " filter
            tshark $filter
            ;;
        4)
            read -p "Enter host: " host
            read -p "Enter port: " port
            nc -v $host $port
            read -p "Press Enter to continue..."
            ;;
        5)
            read -p "Enter target: " target
            traceroute $target
            read -p "Press Enter to continue..."
            ;;
        6)
            read -p "Enter target: " target
            mtr $target
            ;;
        7)
            read -p "Enter domain: " domain
            dig $domain ANY
            read -p "Press Enter to continue..."
            ;;
        8)
            read -p "Enter domain: " domain
            whois $domain
            read -p "Press Enter to continue..."
            ;;
        9)
            read -p "Enter host: " host
            openssl s_client -connect $host:443
            read -p "Press Enter to continue..."
            ;;
        10)
            read -p "Enter URL: " url
            curl -I $url
            read -p "Press Enter to continue..."
            ;;
        11)
            read -p "Enter URL: " url
            wget $url
            read -p "Press Enter to continue..."
            ;;
        12)
            echo "⚠️ Use Hydra ONLY on systems you own!"
            read -p "Enter host: " host
            read -p "Enter service (ssh/ftp/etc): " service
            read -p "Enter username: " username
            read -p "Enter wordlist path: " wordlist
            hydra -l $username -P $wordlist $host $service
            read -p "Press Enter to continue..."
            ;;
        13)
            echo "⚠️ Use SQLMap ONLY on systems you own!"
            read -p "Enter target URL: " url
            sqlmap -u $url --batch
            read -p "Press Enter to continue..."
            ;;
        14)
            read -p "Enter website: " url
            whatweb $url
            read -p "Press Enter to continue..."
            ;;
        15)
            read -p "Enter website: " url
            wafw00f $url
            read -p "Press Enter to continue..."
            ;;
        16)
            read -p "Enter website: " url
            builtwith $url
            read -p "Press Enter to continue..."
            ;;
        0)
            exit 0
            ;;
        *)
            echo "Invalid option!"
            sleep 1
            ;;
    esac
done
