#!/data/data/com.termux/files/usr/bin/bash

echo "🔄 Updating package lists..."
pkg update -y && pkg upgrade -y

echo "📦 Installing essential packages..."
pkg install -y \
    git \
    curl \
    wget \
    nano \
    vim \
    openssh \
    zip \
    unzip \
    termux-api \
    tsu

echo "🔧 Setting up basic SSH..."
mkdir -p ~/.ssh
chmod 700 ~/.ssh

echo "➡️ Generating SSH key..."
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N "" -q

echo "🎨 Applying simple Termux banner..."
cat > $PREFIX/etc/motd << 'EOF'
Welcome to Termux 🎉
Basic environment ready!
EOF

echo "✔️ Setup complete!"
echo "Run 'termux-info' to verify your environment."