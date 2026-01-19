#!/bin/bash
# Installation script for GPT Sidebar

set -e

echo "╔══════════════════════════════════════════════╗"
echo "║     GPT Sidebar Installation Script         ║"
echo "╚══════════════════════════════════════════════╝"
echo ""

# Check Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python 3 is not installed. Please install Python 3.8 or higher."
    exit 1
fi

echo "✓ Python 3 found: $(python3 --version)"

# Check pip
if ! command -v pip3 &> /dev/null; then
    echo "❌ pip3 is not installed. Please install pip3."
    exit 1
fi

echo "✓ pip3 found"

# Install Python dependencies
echo ""
echo "📦 Installing Python dependencies..."
pip3 install -r requirements.txt

echo ""
echo "🌐 Installing Playwright browsers (this may take a few minutes)..."
python3 -m playwright install chromium

echo ""
echo "✅ Installation complete!"
echo ""
echo "Next steps:"
echo "1. Add the plugin to your Neovim config (see README.md)"
echo "2. Restart Neovim"
echo "3. Run :GPTSidebarToggle to open the sidebar"
echo ""
echo "Happy coding! 🚀"
