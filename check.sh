#!/data/data/com.termux/files/usr/bin/bash

echo "🔍 Detecting installed programming languages..."
echo ""

check() {
    if command -v $1 >/dev/null 2>&1; then
        echo "✔️ $2 detected:"
        $1 $3
        echo ""
    else
        echo "❌ $2 not installed"
        echo ""
    fi
}

check python "Python" "--version"
check python3 "Python (python3)" "--version"
check node "Node.js" "--version"
check ruby "Ruby" "--version"
check php "PHP" "--version"
check java "Java" "--version"
check javac "Java Compiler" "--version"
check gcc "GCC (C compiler)" "--version"
check g++ "G++ (C++ compiler)" "--version"
check clang "Clang (C/C++)" "--version"
check go "Go" "version"
check lua "Lua" "-v"
check rustc "Rust" "--version"
check perl "Perl" "--version"
check swift "Swift" "--version"
check kotlinc "Kotlin" "-version"
check r "R language" "--version"
check dart "Dart" "--version"

echo "✅ Scan complete!"
