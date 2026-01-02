#!/data/data/com.termux/files/usr/bin/bash

echo "🔄 Updating Termux..."
pkg update -y && pkg upgrade -y

echo "📦 Installing safe network security tools..."

TOOLS=(
    nmap            # Network scanner for auditing
    tcpdump         # Packet capture
    netcat-openbsd  # Network debugging
    traceroute      # Trace network paths
    mtr             # Combined ping + traceroute
    dnsutils        # dig, nslookup
    iproute2        # ip tool for routing/info
    openssl         # SSL/TLS testing
    wget            # HTTP download testing
    curl            # API/web testing
    whois           # Domain lookup
    hydra           # Password testing for your own systems only
    sqlmap          # SQL injection tester (for your own systems)
    tshark          # Packet analysis (CLI Wireshark)
    socat           # Network relay/debug tool
    ssh             # Secure remote login
)

for pkg_name in "${TOOLS[@]}"; do
    echo "➡️ Installing $pkg_name ..."
    pkg install -y $pkg_name
done

echo ""
echo "🔧 Enabling extra Python-based auditing tools..."
pip install --upgrade pip
pip install wafw00f   # Web application firewall detector
pip install whatweb   # Web fingerprinting
pip install builtwith # Website tech analysis

echo ""
echo "✔️ Installation complete!"
echo "Use these tools only for education, testing, and auditing systems you own."
