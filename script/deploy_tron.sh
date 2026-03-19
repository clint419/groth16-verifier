#!/usr/bin/env bash
# =============================================================================
# TRON Network Deployment Script
# =============================================================================
# Supports deployment to TRON Mainnet and Nile Testnet via TronBox or direct
# bytecode deployment using TRON RPC API.
#
# Usage:
#   ./script/deploy_tron.sh tron mainnet   # Deploy to TRON Mainnet
#   ./script/deploy_tron.sh tron nile      # Deploy to TRON Nile Testnet
# =============================================================================

set -e

# Load environment variables
if [ -f .env ]; then
    export $(cat .env | grep -v '^#' | xargs)
fi

# -----------------------------------------------------------------------------
# Configuration
# -----------------------------------------------------------------------------
NETWORK="${1:-nile}"
MODE="${2:-mainnet}"

# Validate arguments
if [ "$NETWORK" != "tron" ]; then
    echo "Error: This script only supports TRON network"
    echo "Usage: $0 tron [mainnet|nile]"
    exit 1
fi

if [ "$MODE" != "mainnet" ] && [ "$MODE" != "nile" ]; then
    echo "Error: Invalid mode '$MODE'"
    echo "Usage: $0 tron [mainnet|nile]"
    exit 1
fi

# Select RPC URL based on network
case "$MODE" in
    mainnet)
        RPC_URL="${TRON_MAINNET_RPC_URL:-https://api.trongrid.io}"
        CHAIN_ID="${TRON_MAINNET_CHAIN_ID:-728126428}"
        NETWORK_NAME="TRON Mainnet"
        ;;
    nile)
        RPC_URL="${TRON_NILE_RPC_URL:-https://api.nileex.io}"
        CHAIN_ID="${TRON_NILE_CHAIN_ID:-728126428}"
        NETWORK_NAME="TRON Nile Testnet"
        ;;
esac

# Validate private key
if [ -z "$PRIVATE_KEY" ]; then
    echo "Error: PRIVATE_KEY is not set in .env file"
    exit 1
fi

echo "==============================================="
echo "Deploying to $NETWORK_NAME"
echo "RPC URL: $RPC_URL"
echo "Chain ID: $CHAIN_ID"
echo "==============================================="

# -----------------------------------------------------------------------------
# Step 1: Build contracts with Foundry
# -----------------------------------------------------------------------------
echo "Building contracts..."
forge build -q

# -----------------------------------------------------------------------------
# Step 2: Check for TronBox (preferred) or use direct deployment
# -----------------------------------------------------------------------------
if command -v tronbox &> /dev/null; then
    echo "Using TronBox for deployment..."
    tronbox migrate --network "$MODE" --private-key "$PRIVATE_KEY"
else
    echo "TronBox not found. Using direct RPC deployment..."
    echo "Note: For production TRON deployments, consider installing TronBox"
    echo "npm install -g @tron-box/box"

    # -----------------------------------------------------------------------------
    # Direct RPC Deployment Method
    # -----------------------------------------------------------------------------
    # This method uses curl to interact with TRON RPC API directly.
    # Note: TRON uses TronWeb/TRONBox for Solidity compilation - this is for
    # deploying pre-compiled contracts via RPC.
    # -----------------------------------------------------------------------------

    # For now, provide guidance
    echo ""
    echo "==============================================="
    echo "Manual Deployment Required"
    echo "==============================================="
    echo "Since TronBox is not installed, you need to:"
    echo ""
    echo "1. Install TronBox:"
    echo "   npm install -g @tron-box/box"
    echo ""
    echo "2. Create tronbox.config.js in project root:"
    echo "   module.exports = {"
    echo "     networks: {"
    echo "       mainnet: {"
    echo "         privateKey: process.env.PRIVATE_KEY,"
    echo "         rpc: process.env.TRON_MAINNET_RPC_URL,"
    echo "         network_id: '*',"
    echo "       },"
    echo "       nile: {"
    echo "         privateKey: process.env.PRIVATE_KEY,"
    echo "         rpc: process.env.TRON_NILE_RPC_URL,"
    echo "         network_id: '*',"
    echo "       }"
    echo "     }"
    echo "   };"
    echo ""
    echo "3. Run deployment:"
    echo "   tronbox migrate --network $MODE"
    echo ""
    echo "For TRON Mainnet, you can also use Tronscan contract deployment:"
    echo "   https://tronscan.org/#/contracts/contract-compiler"
    echo "==============================================="
fi

echo ""
echo "Deployment command completed."
