#!/bin/bash

echo "🔍 Termux Tool Inventory Scanner"
echo "=================================="
echo "Scanning installed tools and packages..."
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Function to categorize packages
categorize_package() {
    local pkg=$1
    local desc=$2
    
    case $pkg in
        python*|python2*|python3*|pip*|nodejs*|npm|ruby|perl|php|gcc|g++|clang|go|rust|cargo|jdk*|kotlin*)
            echo "Programming Languages" ;;
        git|subversion|mercurial|github-cli)
            echo "Version Control" ;;
        vim|nano|emacs|neovim|micro)
            echo "Text Editors" ;;
        curl|wget|httping|httpie)
            echo "Web Tools" ;;
        ssh|ssh-client|openssh|openssl|telnet|netcat-openbsd|nmap|tcpdump|ettercap|aircrack-ng|hydra|metasploit|sqlmap|nikto|gobuster)
            echo "Networking & Security" ;;
        termux-api|termux-tools|termux-exec|termux-auth|proot|tsu)
            echo "Termux Specific" ;;
        ffmpeg|imagemagick|sox|youtube-dl|yt-dlp|mpv|cmus|mplayer)
            echo "Media Tools" ;;
        zip|unzip|tar|gzip|bzip2|xz-utils|p7zip)
            echo "Archiving Tools" ;;
        make|cmake|autoconf|automake|libtool|pkg-config|binutils)
            echo "Build Tools" ;;
        neofetch|screenfetch|linuxlogo|cowsay|figlet|toilet|lolcat)
            echo "Fun & Display" ;;
        man|info|docs|help2man)
            echo "Documentation" ;;
        fish|zsh|bash-completion)
            echo "Shells & Completion" ;;
        sqlite|mysql|postgresql|mongodb)
            echo "Databases" ;;
        ranger|mc|nnn)
            echo "File Managers" ;;
        htop|btop|iotop|powertop)
            echo "System Monitoring" ;;
        git-lfs|git-secrets|git-flow)
            echo "Git Extensions" ;;
        *)
            # Try to guess from description
            case $desc in
                *"Python"*|*"programming"*|*"compiler"*|*"development"*)
                    echo "Programming Languages" ;;
                *"editor"*|*"text"*|*"code"*)
                    echo "Text Editors" ;;
                *"network"*|*"scan"*|*"security"*|*"hack"*|*"pentest"*)
                    echo "Networking & Security" ;;
                *"download"*|*"web"*|*"http"*)
                    echo "Web Tools" ;;
                *"media"*|*"audio"*|*"video"*|*"image"*)
                    echo "Media Tools" ;;
                *"archive"*|*"compress"*|*"zip"*)
                    echo "Archiving Tools" ;;
                *"shell"*|*"terminal"*)
                    echo "Shells & Completion" ;;
                *"monitor"*|*"system"*|*"process"*)
                    echo "System Monitoring" ;;
                *)
                    echo "Other Tools" ;;
            esac
            ;;
    esac
}

# Function to safely get package description
get_package_description() {
    local pkg=$1
    # Use sed instead of xargs to avoid quote issues, and handle multi-line descriptions
    apt show "$pkg" 2>/dev/null | grep -i "description:" | head -1 | cut -d':' -f2- | sed 's/^[[:space:]]*//;s/[[:space:]]*$//'
}

# Main inventory function
create_inventory() {
    echo -e "${CYAN}📦 Checking package manager...${NC}"
    
    # Check if using apt (Termux default)
    if command -v apt >/dev/null 2>&1; then
        echo -e "${GREEN}✓ Using apt package manager${NC}"
        echo ""
        
        # Get installed packages - more robust method
        packages=$(apt list --installed 2>/dev/null | grep -v "^Listing..." | cut -d'/' -f1)
        
        declare -A categories
        
        total_count=0
        echo -e "${YELLOW}📋 Scanning installed packages...${NC}"
        
        for pkg in $packages; do
            # Skip empty lines
            [[ -z "$pkg" ]] && continue
            
            # Get package description using safe method
            desc=$(get_package_description "$pkg")
            
            category=$(categorize_package "$pkg" "$desc")
            
            # Add to category count
            if [[ -n "${categories[$category]}" ]]; then
                categories[$category]=$((categories[$category] + 1))
            else
                categories[$category]=1
            fi
            
            total_count=$((total_count + 1))
        done
        
        # Display summary
        echo ""
        echo -e "${GREEN}📊 INVENTORY SUMMARY${NC}"
        echo "===================="
        echo -e "Total packages found: ${YELLOW}$total_count${NC}"
        echo ""
        
        echo -e "${CYAN}📂 CATEGORIES:${NC}"
        echo "----------------"
        for category in "${!categories[@]}"; do
            count=${categories[$category]}
            percentage=$((count * 100 / total_count))
            echo -e "${GREEN}✓ $category: ${YELLOW}$count${NC} packages (${BLUE}$percentage%${NC})"
        done | sort
        
        # Show some notable packages
        echo ""
        echo -e "${PURPLE}🎯 NOTABLE TOOLS DETECTED:${NC}"
        echo "----------------------"
        
        # Programming languages
        echo -e "${CYAN}💻 Programming:${NC}"
        apt list --installed 2>/dev/null | grep -E "(python|nodejs|ruby|perl|php|gcc|clang|go|rust)" | cut -d'/' -f1 | head -5 | sed 's/^/  - /'
        
        # Security tools
        echo -e "${RED}🔐 Security:${NC}"
        apt list --installed 2>/dev/null | grep -E "(nmap|metasploit|sqlmap|aircrack|hydra|ettercap)" | cut -d'/' -f1 | head -5 | sed 's/^/  - /'
        
        # Web tools
        echo -e "${BLUE}🌐 Web Tools:${NC}"
        apt list --installed 2>/dev/null | grep -E "(curl|wget|httpie|youtube-dl)" | cut -d'/' -f1 | head -5 | sed 's/^/  - /'
        
    else
        echo -e "${RED}❌ No supported package manager found!${NC}"
        echo "This script currently supports apt (Termux's default)"
    fi
}

# Check for pip packages too - fixed version
check_pip_packages() {
    if command -v pip >/dev/null 2>&1; then
        echo ""
        echo -e "${PURPLE}🐍 Python Pip Packages:${NC}"
        pip list --format=columns 2>/dev/null || pip list 2>/dev/null | head -10
    fi
    
    if command -v pip3 >/dev/null 2>&1; then
        echo ""
        echo -e "${PURPLE}🐍 Python3 Pip Packages:${NC}"
        pip3 list --format=columns 2>/dev/null || pip3 list 2>/dev/null | head -10
    fi
}

# Check for npm packages - fixed version
check_npm_packages() {
    if command -v npm >/dev/null 2>&1; then
        echo ""
        echo -e "${GREEN}📦 NPM Global Packages:${NC}"
        npm list -g --depth=0 2>/dev/null | grep -E "^(├──|└──)" | head -15
    fi
}

# Main execution
create_inventory
check_pip_packages
check_npm_packages

echo ""
echo -e "${GREEN}✅ Inventory complete!${NC}"
echo "You can save this output to a file by running:"
echo -e "${YELLOW}./tool-inventory.sh > my_termux_tools.txt${NC}"