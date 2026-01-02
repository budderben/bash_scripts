#!/data/data/com.termux/files/usr/bin/bash

echo "🔄 Updating Termux..."
pkg update -y && pkg upgrade -y

echo "📦 Installing Top 10 Programming Languages..."

# 1. Python
pkg install -y python

# 2. Node.js
pkg install -y nodejs

# 3. Ruby
pkg install -y ruby

# 4. PHP
pkg install -y php

# 5. Java (OpenJDK)
pkg install -y openjdk-17

# 6. C compiler
pkg install -y clang

# 7. C++ support (clang includes it but we add libs)
pkg install -y libc++ make

# 8. Go
pkg install -y golang

# 9. Lua
pkg install -y lua

# 10. Rust (installer)
echo "Installing Rust (this may take time)..."
pkg install -y rust

echo "✔️ All languages installed successfully!"
echo ""
echo "✨ You can check versions with commands like:"
echo "python --version"
echo "node --version"
echo "php --version"
echo "go version"
echo "rustc --version"
