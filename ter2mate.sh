#!/bin/bash

# Termux Bash Assistant - Your friendly terminal companion
# Features: Process monitoring, file organization, API integration, and chatting

set -e

ASSISTANT_NAME="TerMate"
CONFIG_DIR="$HOME/.termate"
LOG_FILE="$CONFIG_DIR/activity.log"
PROCESS_THRESHOLD=50 # MB
REMINDER_INTERVAL=3600 # seconds (1 hour)
PROJECT_NAME="${PROJECT_NAME:-MyProject}"

# Initialize configuration
init_config() {
    mkdir -p "$CONFIG_DIR"
    mkdir -p "$CONFIG_DIR/projects"
    mkdir -p "$HOME/bash_scripts"
    mkdir -p "$HOME/python_scripts"
    mkdir -p "$HOME/downloads"
    
    if [ ! -f "$CONFIG_DIR/last_reminder" ]; then
        echo $(date +%s) > "$CONFIG_DIR/last_reminder"
    fi
}

# Friendly greeting
greet() {
    echo ""
    echo "╔════════════════════════════════════════╗"
    echo "║  Welcome to $ASSISTANT_NAME - Your Terminal Friend  ║"
    echo "║  Ready to help with your terminal needs║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    echo "💡 Try: monitor, organize, clone <url>, notify, help, or just chat!"
    echo ""
}

# Help menu
show_help() {
    cat <<EOF
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
$ASSISTANT_NAME Command Reference
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

📊 SYSTEM MONITORING:
  monitor          - Check top memory-consuming processes
  disk             - Show disk usage stats
  processes        - List all running processes
  temp             - Show device temperature (if available)

📁 FILE ORGANIZATION:
  organize         - Auto-sort files into folders
  organize deep    - Recursive organization
  
🌐 DOWNLOAD & CLONE:
  clone <url>      - Git clone a repository
  wget <url>       - Download file with wget
  curl <url>       - Download with curl
  curl -O <url>    - Download and save file

📞 PHONE FEATURES (Termux API):
  call <number>    - Make a call
  sms <number> <message> - Send SMS
  contact          - Open contacts
  location         - Get GPS location
  vibrate          - Vibrate phone
  torch on/off     - Toggle flashlight
  screenshot       - Take a screenshot
  notify <msg>     - Send notification
  
📝 PROJECT MANAGEMENT:
  project set <name> - Set project name
  remind           - Manual project reminder
  status           - Show your status
  
🎯 GENERAL:
  help             - Show this menu
  clear            - Clear screen
  exit             - Exit assistant
  
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
EOF
}

# Monitor processes
monitor_processes() {
    echo ""
    echo "🔍 Top Memory-Consuming Processes:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    
    # Get top processes by memory
    ps aux --sort=-%mem | head -6 | awk '{print $2, $4, $11}' | column -t
    
    echo ""
    
    # Check for processes exceeding threshold
    high_mem=$(ps aux --sort=-%mem | awk -v threshold=$PROCESS_THRESHOLD 'NR>1 && $4 > threshold {print $11, "(" $4 "%)"} NR==6 {exit}')
    
    if [ ! -z "$high_mem" ]; then
        echo "⚠️  Alert! High memory usage detected:"
        echo "$high_mem"
        send_notification "⚠️ High Memory Process Detected in $high_mem"
    else
        echo "✅ All processes within normal limits"
    fi
    echo ""
}

# Show disk usage
show_disk_usage() {
    echo ""
    echo "💾 Disk Usage Statistics:"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    df -h | tail -5
    echo ""
}

# Auto-organize files
organize_files() {
    local deep_flag=$1
    echo ""
    echo "📂 Organizing files into categories..."
    
    # Create base directories if they don't exist
    mkdir -p "$HOME/bash_scripts" "$HOME/python_scripts" "$HOME/documents" "$HOME/images" "$HOME/videos" "$HOME/archives" "$HOME/downloads"
    
    local source_dir=$HOME
    [ "$deep_flag" == "deep" ] && source_dir=$HOME && echo "🔄 Deep scanning mode..."
    
    local count=0
    
    # Organize files in current or home directory
    find "$source_dir" -maxdepth 2 -type f 2>/dev/null | while read file; do
        case "$(basename "$file")" in
            *.sh) [ "$file" != "$HOME/bash_scripts/"* ] && mv "$file" "$HOME/bash_scripts/" 2>/dev/null && ((count++)) ;;
            *.py) [ "$file" != "$HOME/python_scripts/"* ] && mv "$file" "$HOME/python_scripts/" 2>/dev/null && ((count++)) ;;
            *.pdf|*.doc*|*.txt) [ "$file" != "$HOME/documents/"* ] && mv "$file" "$HOME/documents/" 2>/dev/null && ((count++)) ;;
            *.jpg|*.png|*.jpeg|*.gif) [ "$file" != "$HOME/images/"* ] && mv "$file" "$HOME/images/" 2>/dev/null && ((count++)) ;;
            *.mp4|*.mkv|*.mov) [ "$file" != "$HOME/videos/"* ] && mv "$file" "$HOME/videos/" 2>/dev/null && ((count++)) ;;
            *.zip|*.tar|*.gz|*.rar) [ "$file" != "$HOME/archives/"* ] && mv "$file" "$HOME/archives/" 2>/dev/null && ((count++)) ;;
        esac
    done
    
    echo "✅ File organization complete!"
    echo "📊 Directory structure:"
    ls -lhd $HOME/{bash_scripts,python_scripts,documents,images,videos,archives,downloads} 2>/dev/null | awk '{print $9, "- " $5}'
    echo ""
}

# Termux API: Send SMS
send_sms() {
    local number=$1
    local message=$2
    
    if [ -z "$number" ] || [ -z "$message" ]; then
        echo "❌ Usage: sms <number> <message>"
        return 1
    fi
    
    if command -v termux-sms-send &> /dev/null; then
        termux-sms-send -n "$number" "$message"
        echo "✅ SMS sent to $number"
        send_notification "SMS sent to $number"
    else
        echo "❌ Termux SMS API not available. Install termux-api package."
    fi
}

# Termux API: Make call
make_call() {
    local number=$1
    
    if [ -z "$number" ]; then
        echo "❌ Usage: call <number>"
        return 1
    fi
    
    if command -v termux-telephony-call &> /dev/null; then
        termux-telephony-call "$number"
        echo "📞 Calling $number..."
        send_notification "Calling $number"
    else
        echo "❌ Termux telephony API not available."
    fi
}

# Termux API: Get location
get_location() {
    if command -v termux-location &> /dev/null; then
        echo "📍 Getting your location..."
        termux-location -p network
    else
        echo "❌ Location API not available."
    fi
}

# Termux API: Toggle flashlight
toggle_torch() {
    local state=$1
    
    if command -v termux-torch &> /dev/null; then
        if [ "$state" == "on" ]; then
            termux-torch on
            echo "🔦 Flashlight ON"
        elif [ "$state" == "off" ]; then
            termux-torch off
            echo "🔦 Flashlight OFF"
        fi
        send_notification "Flashlight turned $state"
    else
        echo "❌ Torch API not available."
    fi
}

# Termux API: Take screenshot
take_screenshot() {
    if command -v termux-take-photo &> /dev/null; then
        local filename="$HOME/downloads/screenshot_$(date +%Y%m%d_%H%M%S).png"
        termux-take-photo -f "$filename"
        echo "📸 Screenshot saved: $filename"
        send_notification "Screenshot taken"
    else
        echo "❌ Camera API not available."
    fi
}

# Termux API: Vibrate
vibrate_phone() {
    local duration=${1:-500}
    
    if command -v termux-vibrate &> /dev/null; then
        termux-vibrate -d "$duration"
        echo "📳 Vibration activated for ${duration}ms"
    else
        echo "❌ Vibration API not available."
    fi
}

# Termux API: Send notification
send_notification() {
    local message=$1
    
    if command -v termux-notification &> /dev/null; then
        termux-notification --title "$ASSISTANT_NAME" --content "$message"
    fi
    
    # Log the notification
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" >> "$LOG_FILE"
}

# Project reminder
project_reminder() {
    local last_reminder=$(cat "$CONFIG_DIR/last_reminder")
    local current_time=$(date +%s)
    local time_diff=$((current_time - last_reminder))
    
    if [ $time_diff -gt $REMINDER_INTERVAL ]; then
        echo ""
        echo "╔═══════════════════════════════════════╗"
        echo "║  🎯 Project Reminder!                 ║"
        echo "║  Don't forget about: $PROJECT_NAME"
        echo "║  Keep up the great work! 💪           ║"
        echo "╚═══════════════════════════════════════╝"
        echo ""
        send_notification "📌 Remember to work on $PROJECT_NAME!"
        echo $(date +%s) > "$CONFIG_DIR/last_reminder"
    fi
}

# Clone repository
clone_repo() {
    local url=$1
    
    if [ -z "$url" ]; then
        echo "❌ Usage: clone <repository-url>"
        return 1
    fi
    
    echo "🔄 Cloning repository..."
    git clone "$url"
    echo "✅ Repository cloned successfully!"
}

# Download with wget
download_wget() {
    local url=$1
    
    if [ -z "$url" ]; then
        echo "❌ Usage: wget <url>"
        return 1
    fi
    
    echo "⬇️  Downloading with wget..."
    wget -P "$HOME/downloads/" "$url"
    echo "✅ Download complete!"
}

# Download with curl
download_curl() {
    local url=$1
    local output=$2
    
    if [ -z "$url" ]; then
        echo "❌ Usage: curl <url> or curl -O <url>"
        return 1
    fi
    
    echo "⬇️  Downloading with curl..."
    if [ "$output" == "-O" ]; then
        curl -o "$HOME/downloads/$(basename "$url")" "$url"
    else
        curl -o "${output:=$HOME/downloads/download}" "$url"
    fi
    echo "✅ Download complete!"
}

# Friendly chat responses
chat_response() {
    local input=$(echo "$1" | tr '[:upper:]' '[:lower:]')
    
    case "$input" in
        "hi"|"hello"|"hey"|"sup")
            echo "👋 Hey there! How can I help you today?"
            ;;
        "thank you"|"thanks"|"thx")
            echo "🙌 You're welcome! Always happy to help!"
            ;;
        "how are you")
            echo "😊 I'm doing great! Ready to assist you with anything terminal-related!"
            ;;
        "what is your name")
            echo "I'm $ASSISTANT_NAME, your friendly Termux assistant! 🤖"
            ;;
        "joke"|"tell me a joke")
            echo "😄 Why did the developer go broke? Because they used up all their cache!"
            ;;
        "motivate me"|"motivation")
            echo "💪 You've got this! Keep coding, keep learning, keep growing! 🚀"
            ;;
        *)
            echo "🤔 I'm not sure about that, but I'm here to help! Try 'help' to see what I can do."
            ;;
    esac
}

# Main interactive loop
main_loop() {
    init_config
    greet
    
    while true; do
        echo ""
        read -p "$ASSISTANT_NAME> " user_input
        
        if [ -z "$user_input" ]; then
            continue
        fi
        
        case "$user_input" in
            monitor)
                monitor_processes
                ;;
            disk)
                show_disk_usage
                ;;
            processes)
                ps aux | head -15
                ;;
            organize)
                organize_files
                ;;
            "organize deep")
                organize_files "deep"
                ;;
            help)
                show_help
                ;;
            clear)
                clear
                ;;
            remind)
                project_reminder
                ;;
            "project set "*)
                PROJECT_NAME="${user_input#project set }"
                echo "✅ Project set to: $PROJECT_NAME"
                ;;
            "clone "*)
                clone_repo "${user_input#clone }"
                ;;
            "wget "*)
                download_wget "${user_input#wget }"
                ;;
            "curl "*)
                download_curl ${user_input#curl }
                ;;
            "sms "*)
                # Format: sms <number> <message>
                args=(${user_input#sms })
                send_sms "${args[0]}" "${args[@]:1}"
                ;;
            "call "*)
                make_call "${user_input#call }"
                ;;
            location)
                get_location
                ;;
            "torch on")
                toggle_torch "on"
                ;;
            "torch off")
                toggle_torch "off"
                ;;
            screenshot)
                take_screenshot
                ;;
            "vibrate "*)
                vibrate_phone "${user_input#vibrate }"
                ;;
            "notify "*)
                send_notification "${user_input#notify }"
                ;;
            status)
                echo "📊 Current Status:"
                echo "  Project: $PROJECT_NAME"
                echo "  User: $(whoami)"
                echo "  Home: $HOME"
                echo "  Time: $(date)"
                ;;
            exit|quit)
                echo "👋 Goodbye! Keep coding! 🚀"
                break
                ;;
            *)
                # Check if it looks like a system command
                if [[ "$user_input" =~ ^(ls|cat|echo|pwd|cd|mkdir|rm|cp|mv|grep|find|apt|pkg|chmod|chown|nano|vi|vim|node|python|python3|npm|java|gcc|git|make|curl|wget|tar|unzip|zip|df|du|top|htop|ps|kill|systemctl|service|sudo|which|whereis|file|stat|date|time|ping|netstat|ifconfig|ip|ssh|scp|ftp|sftp) ) ]; then
                    echo ""
                    echo "🔧 Executing command: $user_input"
                    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
                    eval "$user_input"
                    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
                else
                    chat_response "$user_input"
                fi
                ;;
        esac
    done
}

# Run the assistant
main_loop
