#!/bin/bash
# SCRIPT DE RESTAURATION DE L'ENVIRONNEMENT TAURI
# Exécuter pour restaurer l'environnement de build Windows

echo "🔧 RESTAURATION DE L'ENVIRONNEMENT TAURI..."

# 1. Installer Rust si nécessaire
if ! command -v rustc &> /dev/null; then
    echo "�� Installation de Rust..."
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
fi

# 2. Configurer la toolchain Windows
echo "🎯 Configuration Windows target..."
rustup target add x86_64-pc-windows-gnu
sudo apt update && sudo apt install -y gcc-mingw-w64-x86-64

# 3. Configuration Cargo pour MinGW
mkdir -p .cargo
cat > .cargo/config.toml << 'CONFIG'
[target.x86_64-pc-windows-gnu]
linker = "x86_64-w64-mingw32-gcc"
ar = "x86_64-w64-mingw32-gcc-ar"
CONFIG

# 4. Vérifier la compilation
echo "🔨 Test de compilation..."
cd src-tauri
cargo check --target x86_64-pc-windows-gnu

echo "🎉 ENVIRONNEMENT RESTAURÉ !"
echo "Commandes disponibles:"
echo "  cargo build --target x86_64-pc-windows-gnu --release"
echo "  cargo check --target x86_64-pc-windows-gnu"
