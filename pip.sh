#!/data/data/com.termux/files/usr/bin/bash

echo "🔄 Checking Python..."
if ! command -v python >/dev/null 2>&1; then
    echo "❌ Python is not installed!"
    echo "👉 Install it using: pkg install python -y"
    exit 1
fi

echo "📦 Upgrading pip..."
pip install --upgrade pip wheel setuptools

echo "📚 Installing useful Python libraries..."

# Terminal & formatting
pip install rich colorama tabulate

# Requests & APIs
pip install requests httpx beautifulsoup4 lxml

# Data handling
pip install pandas numpy

# File operations
pip install python-dotenv pathlib

# Networking / automation
pip install paramiko scapy

# CLI tools
pip install click typer

# Background tasks
pip install schedule

echo ""
echo "✔️ All useful Python libraries installed!"
