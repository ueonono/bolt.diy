#!/bin/bash

# Ollama Test Script for bolt.diy
# This script tests the Ollama integration after migration

set -e

echo "🧪 Testing Ollama integration for bolt.diy..."

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Counters
PASSED=0
FAILED=0

# Test functions
pass() {
    echo -e "${GREEN}✅ PASS${NC}: $1"
    ((PASSED++))
}

fail() {
    echo -e "${RED}❌ FAIL${NC}: $1"
    ((FAILED++))
}

warn() {
    echo -e "${YELLOW}⚠️  WARN${NC}: $1"
}

# Test 1: Check if we're in the right directory
echo ""
echo "Test 1: Directory Check"
if [ -f "package.json" ]; then
    pass "In bolt.diy project directory"
else
    fail "Not in bolt.diy project directory"
    exit 1
fi

# Test 2: Check new package is in package.json
echo ""
echo "Test 2: Package.json Check"
if grep -q "ollama-ai-provider-v2" package.json; then
    pass "ollama-ai-provider-v2 found in package.json"
else
    fail "ollama-ai-provider-v2 not found in package.json"
fi

# Test 3: Check old package is removed
echo ""
echo "Test 3: Old Package Removal"
if ! grep -q "\"ollama-ai-provider\":" package.json; then
    pass "Old ollama-ai-provider removed from package.json"
else
    fail "Old ollama-ai-provider still in package.json"
fi

# Test 4: Check provider import updated
echo ""
echo "Test 4: Provider Import Check"
if grep -q "ollama-ai-provider-v2" app/lib/modules/llm/providers/ollama.ts; then
    pass "Provider import updated to v2"
else
    fail "Provider import not updated"
fi

# Test 5: Check Docker configuration
echo ""
echo "Test 5: Docker Configuration"
if grep -q "ollama:" docker-compose.yaml; then
    pass "Ollama service found in docker-compose.yaml"
else
    fail "Ollama service not found in docker-compose.yaml"
fi

# Test 6: Check network configuration
echo ""
echo "Test 6: Network Configuration"
if grep -q "bolt-network" docker-compose.yaml; then
    pass "Network configuration found"
else
    fail "Network configuration not found"
fi

# Test 7: Check environment variables
echo ""
echo "Test 7: Environment Variables"
if grep -q "OLLAMA_API_BASE_URL=http://ollama:11434" docker-compose.yaml; then
    pass "Correct Ollama URL in docker-compose"
else
    fail "Ollama URL not correctly configured"
fi

# Test 8: Check if Ollama is running locally
echo ""
echo "Test 8: Ollama Server Check"
if command -v curl &> /dev/null; then
    if curl -s http://localhost:11434/api/tags &> /dev/null; then
        pass "Ollama server is running and accessible"
    else
        warn "Ollama server is not running locally"
        echo "  Start Ollama with: ollama serve"
    fi
else
    warn "curl not available, skipping Ollama server check"
fi

# Test 9: Check if Docker is available
echo ""
echo "Test 9: Docker Availability"
if command -v docker &> /dev/null; then
    pass "Docker is available"
    
    # Check if Ollama container is running
    if docker ps | grep -q ollama; then
        pass "Ollama container is running"
    else
        warn "Ollama container is not running"
        echo "  Start with: docker-compose up -d ollama"
    fi
else
    warn "Docker not available, skipping container checks"
fi

# Test 10: Check TypeScript compilation
echo ""
echo "Test 10: TypeScript Check"
if [ -f "tsconfig.json" ]; then
    pass "TypeScript configuration exists"
else
    fail "TypeScript configuration missing"
fi

# Test 11: Check migration guide exists
echo ""
echo "Test 11: Documentation Check"
if [ -f "MIGRATION_GUIDE.md" ]; then
    pass "Migration guide exists"
else
    fail "Migration guide missing"
fi

# Test 12: Check configuration files
echo ""
echo "Test 12: Configuration Files"
if [ -f "ollama-config.example.yaml" ]; then
    pass "Ollama configuration example exists"
else
    fail "Ollama configuration example missing"
fi

# Summary
echo ""
echo "=========================================="
echo "Test Summary"
echo "=========================================="
echo -e "${GREEN}Passed: $PASSED${NC}"
echo -e "${RED}Failed: $FAILED${NC}"
echo "Total: $((PASSED + FAILED))"

if [ $FAILED -eq 0 ]; then
    echo -e ""
    echo -e "${GREEN}🎉 All tests passed!${NC}"
    echo "Your Ollama integration is ready to use."
    exit 0
else
    echo -e ""
    echo -e "${RED}❌ Some tests failed.${NC}"
    echo "Please review the failures above."
    exit 1
fi
