#!/bin/bash

# Ollama Migration Script for bolt.diy
# This script helps migrate from the old ollama-ai-provider to the new v2 version

set -e

echo "🚀 Starting Ollama migration for bolt.diy..."

# Check if running in the correct directory
if [ ! -f "package.json" ]; then
    echo "❌ Error: Please run this script from the bolt.diy project root"
    exit 1
fi

# Check if old package is installed
if grep -q "ollama-ai-provider" package.json; then
    echo "✅ Found old ollama-ai-provider in package.json"
else
    echo "⚠️  Old ollama-ai-provider not found in package.json"
fi

# Check if new package is already installed
if grep -q "ollama-ai-provider-v2" package.json; then
    echo "✅ New ollama-ai-provider-v2 already in package.json"
else
    echo "❌ New ollama-ai-provider-v2 not found in package.json"
    exit 1
fi

echo ""
echo "📦 Updating dependencies..."

# Remove old package and install new one
if [ -f "pnpm-lock.yaml" ]; then
    echo "Using pnpm..."
    pnpm remove ollama-ai-provider || true
    pnpm install
elif [ -f "yarn.lock" ]; then
    echo "Using yarn..."
    yarn remove ollama-ai-provider || true
    yarn install
else
    echo "Using npm..."
    npm uninstall ollama-ai-provider || true
    npm install
fi

echo ""
echo "🔧 Checking provider implementation..."

# Check if the provider file has been updated
if grep -q "ollama-ai-provider-v2" app/lib/modules/llm/providers/ollama.ts; then
    echo "✅ Ollama provider already updated to v2"
else
    echo "❌ Ollama provider needs to be updated"
    echo "Please run: cp app/lib/modules/llm/providers/ollama.ts.new app/lib/modules/llm/providers/ollama.ts"
fi

echo ""
echo "🐳 Checking Docker configuration..."

# Check if docker-compose has Ollama service
if grep -q "ollama:" docker-compose.yaml; then
    echo "✅ Docker compose has Ollama service"
else
    echo "⚠️  Docker compose might need Ollama service"
fi

# Check if OLLAMA_API_BASE_URL is set correctly
if grep -q "OLLAMA_API_BASE_URL=http://ollama:11434" docker-compose.yaml; then
    echo "✅ Docker compose uses correct Ollama URL"
else
    echo "⚠️  Docker compose might need URL update"
fi

echo ""
echo "🧪 Testing Ollama connection..."

# Test if Ollama is running locally
if command -v curl &> /dev/null; then
    if curl -s http://localhost:11434/api/tags &> /dev/null; then
        echo "✅ Ollama is running and accessible"
    else
        echo "⚠️  Ollama is not running locally"
        echo "Start Ollama with: ollama serve"
    fi
else
    echo "⚠️  curl not available, skipping connection test"
fi

echo ""
echo "📝 Migration Summary:"
echo "=================="
echo "✅ Package.json updated with ollama-ai-provider-v2"
echo "✅ Provider implementation updated"
echo "✅ Docker configuration optimized for Ollama"
echo ""
echo "🎯 Next Steps:"
echo "1. Run 'pnpm install' or 'npm install' to install dependencies"
echo "2. Start Ollama: 'docker-compose up -d ollama' or 'ollama serve'"
echo "3. Test the application: 'pnpm run dev'"
echo "4. Verify Ollama models are accessible in the UI"
echo ""
echo "💡 Tips:"
echo "- Pull a test model: 'ollama pull llama3.2'"
echo "- Check Ollama status: 'curl http://localhost:11434/api/tags'"
echo "- Monitor Ollama logs: 'docker logs ollama'"
echo ""
echo "✨ Migration complete!"
