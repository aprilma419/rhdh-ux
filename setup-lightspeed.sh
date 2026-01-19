#!/bin/bash

# Setup script for Developer Lightspeed in RHDH local
# This script automates the setup process described in developer-lightspeed/README.md
# Reference: https://github.com/redhat-developer/rhdh-local/blob/main/developer-lightspeed/README.md

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$SCRIPT_DIR"

echo "=========================================="
echo "Developer Lightspeed Setup"
echo "=========================================="
echo ""

# Check if required directories exist
if [ ! -d "developer-lightspeed" ]; then
    echo "❌ Error: developer-lightspeed directory not found. Are you in the rhdh-local directory?"
    exit 1
fi

if [ ! -d "configs/dynamic-plugins" ]; then
    echo "❌ Error: configs/dynamic-plugins directory not found. Are you in the rhdh-local directory?"
    exit 1
fi

# Step 1: Update dynamic-plugins.override.yaml
echo "📦 Step 1: Setting up dynamic plugin configuration..."
OVERRIDE_FILE="configs/dynamic-plugins/dynamic-plugins.override.yaml"
# Path is relative to the override file's location (configs/dynamic-plugins/)
LIGHTSPEED_INCLUDE="../../developer-lightspeed/configs/dynamic-plugins/dynamic-plugins.lightspeed.yaml"

if [ ! -f "$OVERRIDE_FILE" ]; then
    # Create new override file with lightspeed included
    cat > "$OVERRIDE_FILE" << EOF
includes:
  - dynamic-plugins.default.yaml
  - $LIGHTSPEED_INCLUDE

# Below you can add your own custom dynamic plugins, including local ones.
plugins: []
EOF
    echo "✅ Created $OVERRIDE_FILE with Lightspeed plugins enabled"
else
    # Check if lightspeed is already included (check for both relative path formats)
    if grep -q "dynamic-plugins.lightspeed.yaml" "$OVERRIDE_FILE" 2>/dev/null; then
        echo "✅ Lightspeed plugins already configured in $OVERRIDE_FILE"
    else
        echo "⚠️  $OVERRIDE_FILE already exists."
        echo "   Please manually add the following to your 'includes' section:"
        echo ""
        echo "   includes:"
        echo "     - dynamic-plugins.default.yaml"
        echo "     - $LIGHTSPEED_INCLUDE"
        echo ""
    fi
fi

# Step 2: Copy lightspeed app config
echo ""
echo "⚙️  Step 2: Setting up app configuration..."
LIGHTSPEED_APP_CONFIG_EXAMPLE="developer-lightspeed/configs/app-config/app-config.lightspeed.local.example.yaml"
LIGHTSPEED_APP_CONFIG="developer-lightspeed/configs/app-config/app-config.lightspeed.local.yaml"

if [ -f "$LIGHTSPEED_APP_CONFIG_EXAMPLE" ]; then
    if [ ! -f "$LIGHTSPEED_APP_CONFIG" ]; then
        cp "$LIGHTSPEED_APP_CONFIG_EXAMPLE" "$LIGHTSPEED_APP_CONFIG"
        echo "✅ Created $LIGHTSPEED_APP_CONFIG"
    else
        echo "✅ $LIGHTSPEED_APP_CONFIG already exists"
    fi
else
    echo "⚠️  Example config not found at $LIGHTSPEED_APP_CONFIG_EXAMPLE"
fi

# Step 3: Set up environment variables
echo ""
echo "🔧 Step 3: Setting up environment variables..."
if [ ! -f ".env" ]; then
    if [ -f "default.env" ]; then
        cp default.env .env
        echo "✅ Created .env file from default.env"
    else
        echo "⚠️  default.env not found, creating minimal .env file..."
        cat > ".env" << EOF
# Developer Lightspeed Configuration
LLM_SERVER_ID=ollama
LLM_SERVER_URL=http://ollama:11434/v1
LLM_SERVER_TOKEN=dummy
OLLAMA_MODEL=llama3.2:1b
# For question validation (optional)
VALIDATION_MODEL=llama3.2:1b
EOF
        echo "✅ Created minimal .env file"
    fi
else
    echo "✅ .env file already exists"
    echo "   Ensure the following variables are configured:"
    echo "   - LLM_SERVER_ID=ollama"
    echo "   - LLM_SERVER_URL=http://ollama:11434/v1"
    echo "   - LLM_SERVER_TOKEN=dummy"
    echo "   - OLLAMA_MODEL=llama3.2:1b"
    echo "   - VALIDATION_MODEL=llama3.2:1b (for question validation)"
fi

# Interactive setup menu
echo ""
echo "=========================================="
echo "Choose Your Setup Configuration"
echo "=========================================="
echo ""
echo "No Question Validation"
echo "---"
echo "1) Ollama (recommended for beginners)"
echo "2) Bring your own model (external LLM server)"
echo ""
echo "Question Validation Options"
echo "Note: Requires higher context size models"
echo "---"
echo "3) Ollama with question validation"
echo "4) Bring your own model with question validation"
echo ""
echo "0) Skip - just configure files, don't start containers"
echo ""

validate_choice() {
    local choice=$1
    if [[ ! "$choice" =~ ^[0-4]$ ]]; then
        echo "❌ Invalid choice. Please enter 0, 1, 2, 3, or 4."
        return 1
    fi
    return 0
}

validate_runtime() {
    local runtime=$1
    if [[ "$runtime" != "podman" && "$runtime" != "docker" ]]; then
        echo "❌ Invalid runtime. Please enter 'podman' or 'docker'."
        return 1
    fi
    return 0
}

while true; do
    echo -n "Enter your choice (0-4): "
    read -r choice
    if validate_choice "$choice"; then
        break
    fi
done

if [ "$choice" == "0" ]; then
    echo ""
    echo "🎉 Configuration complete! Files have been set up."
    echo ""
    echo "📖 To start Developer Lightspeed later, run:"
    echo "   bash ./developer-lightspeed/scripts/start-lightspeed.sh"
    echo ""
    echo "📖 For detailed instructions, see developer-lightspeed/README.md"
    exit 0
fi

while true; do
    echo -n "Enter container runtime (podman or docker): "
    read -r runtime
    if validate_runtime "$runtime"; then
        break
    fi
done

echo ""
echo "🚀 Starting Developer Lightspeed..."
echo ""

case $choice in
    1)
        echo "📋 Starting with Ollama (no validation)..."
        $runtime compose -f "$ROOT_DIR/compose.yaml" -f "$ROOT_DIR/developer-lightspeed/compose-with-ollama.yaml" up -d
        ;;
    2)
        echo "📋 Starting with your own model (no validation)..."
        $runtime compose -f "$ROOT_DIR/compose.yaml" -f "$ROOT_DIR/developer-lightspeed/compose.yaml" up -d
        ;;
    3)
        echo "📋 Starting with Ollama and question validation..."
        $runtime compose -f "$ROOT_DIR/compose.yaml" -f "$ROOT_DIR/developer-lightspeed/compose-with-ollama.yaml" -f "$ROOT_DIR/developer-lightspeed/compose-with-validation.yaml" up -d
        ;;
    4)
        echo "📋 Starting with your own model and question validation..."
        $runtime compose -f "$ROOT_DIR/compose.yaml" -f "$ROOT_DIR/developer-lightspeed/compose.yaml" -f "$ROOT_DIR/developer-lightspeed/compose-with-validation.yaml" up -d
        ;;
esac

echo ""
echo "✅ Setup complete!"
echo ""
echo "🌐 Access Developer Lightspeed at: http://localhost:7007/lightspeed"
echo ""
echo "📊 Check service status with: $runtime compose ps"
echo "📝 View logs with: $runtime logs <container-name>"
echo ""
echo "📖 For troubleshooting, see: developer-lightspeed/README.md#troubleshooting"
echo ""
echo "🧹 To cleanup, run one of the following based on your setup:"
echo ""
echo "   # Ollama (no validation):"
echo "   $runtime compose -f compose.yaml -f developer-lightspeed/compose-with-ollama.yaml down -v"
echo ""
echo "   # Ollama (with validation):"
echo "   $runtime compose -f compose.yaml -f developer-lightspeed/compose-with-ollama.yaml -f developer-lightspeed/compose-with-validation.yaml down -v"
echo ""
echo "   # Own model (no validation):"
echo "   $runtime compose -f compose.yaml -f developer-lightspeed/compose.yaml down -v"
echo ""
echo "   # Own model (with validation):"
echo "   $runtime compose -f compose.yaml -f developer-lightspeed/compose.yaml -f developer-lightspeed/compose-with-validation.yaml down -v"
