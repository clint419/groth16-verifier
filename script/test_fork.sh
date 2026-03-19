#!/bin/bash
# =============================================================================
# Foundry Mainnet Fork Testing Script
# =============================================================================
# Usage:
#   ./script/test_fork.sh                         # Uses publicnode RPC (default)
#   ./script/test_fork.sh <CUSTOM_RPC_URL>        # Uses custom RPC
#   MAINNET_RPC_URL=https://... ./script/test_fork.sh   # Uses env var RPC
#
# Prerequisites:
#   - foundry (forge, cast) installed: https://getfoundry.sh/
#   - Optional: Alchemy/Infura API key for stable RPC
# =============================================================================

set -e

# Default RPC URL (publicnode - no auth required, stable)
DEFAULT_RPC="https://ethereum.publicnode.com"

# Priority: CLI arg > env var > default
if [ -n "$1" ]; then
    MAINNET_RPC_URL="$1"
elif [ -n "$MAINNET_RPC_URL" ]; then
    MAINNET_RPC_URL="$MAINNET_RPC_URL"
else
    MAINNET_RPC_URL="$DEFAULT_RPC"
fi

echo "============================================"
echo " Foundry Mainnet Fork Testing"
echo "============================================"
echo " RPC URL: $MAINNET_RPC_URL"
echo ""

# Check if forge is installed
if ! command -v forge &> /dev/null; then
    echo "ERROR: forge not found. Install foundry: https://getfoundry.sh/"
    exit 1
fi

echo "Forge version: $(forge --version)"
echo ""

# =============================================================================
# Step 1: Build contracts
# =============================================================================
echo ">>> [1/4] Building contracts..."
forge build
echo ""

# =============================================================================
# Step 2: Run fork tests (Mainnet Fork)
# =============================================================================
echo ">>> [2/4] Running fork tests (Mainnet Fork)..."
MAINNET_RPC_URL="$MAINNET_RPC_URL" forge test -vvv --match-path test/MainVerifier.fork.t.sol
echo ""

# =============================================================================
# Step 3: Run all non-fork tests
# =============================================================================
echo ">>> [3/4] Running all non-fork tests..."
forge test -vvv --no-match-path test/MainVerifier.fork.t.sol
echo ""

# =============================================================================
# Step 4: Run all tests (fork + non-fork)
# =============================================================================
echo ">>> [4/4] Running all tests together..."
MAINNET_RPC_URL="$MAINNET_RPC_URL" forge test -vvv
echo ""

echo "============================================"
echo " All tests completed successfully!"
echo "============================================"
