# Makefile for Foundry Project

.PHONY: build test clean help

# Load environment variables from .env file
ifneq (,$(wildcard .env))
    include .env
    export
endif

# =============================================================================
# Build & Test
# =============================================================================

build:
	@echo "Building project..."
	@forge build -q

test:
	@echo "Running tests..."
	@forge test --gas-report

clean:
	@echo "Cleaning build artifacts..."
	@rm -rf out

# =============================================================================
# Ethereum Deployment
# =============================================================================

deploy-eth-mainnet:
	@echo "Deploying to Ethereum Mainnet..."
	@if [ -z "$(PRIVATE_KEY)" ] || [ -z "$(ETH_MAINNET_RPC_URL)" ]; then \
		echo "ERROR: PRIVATE_KEY and ETH_MAINNET_RPC_URL must be set in .env file"; \
		echo "Copy .env.example to .env and fill in your values"; \
		exit 1; \
	fi
	@forge script script/DeployEthMainnet.s.sol:DeployEthMainnet \
		--rpc-url $(ETH_MAINNET_RPC_URL) \
		--private-key $(PRIVATE_KEY) \
		--broadcast \
		--verify \
		-vvv

deploy-eth-sepolia:
	@echo "Deploying to Ethereum Sepolia..."
	@if [ -z "$(PRIVATE_KEY)" ] || [ -z "$(ETH_SEPOLIA_RPC_URL)" ]; then \
		echo "ERROR: PRIVATE_KEY and ETH_SEPOLIA_RPC_URL must be set in .env file"; \
		echo "Copy .env.example to .env and fill in your values"; \
		exit 1; \
	fi
	@forge script script/DeployEthSepolia.s.sol:DeployEthSepolia \
		--rpc-url $(ETH_SEPOLIA_RPC_URL) \
		--private-key $(PRIVATE_KEY) \
		--broadcast \
		--verify \
		-vvv

# =============================================================================
# TRON Deployment
# =============================================================================

deploy-tron-mainnet:
	@echo "Deploying to TRON Mainnet..."
	@./script/deploy_tron.sh tron mainnet

deploy-tron-nile:
	@echo "Deploying to TRON Nile Testnet..."
	@./script/deploy_tron.sh tron nile

# =============================================================================
# Contract Verification
# =============================================================================

verify-eth-mainnet:
	@echo "Verifying contract on Etherscan..."
	@if [ -z "$(CONTRACT_ADDRESS)" ] || [ -z "$(CONTRACT_NAME)" ]; then \
		echo "ERROR: CONTRACT_ADDRESS and CONTRACT_NAME must be set"; \
		echo "Usage: make verify-eth-mainnet CONTRACT_ADDRESS=0x... CONTRACT_NAME=MainVerifier"; \
		exit 1; \
	fi
	@forge verify-contract --chain-id 1 $(CONTRACT_ADDRESS) src/$(CONTRACT_NAME).sol:$(CONTRACT_NAME) --etherscan-api-key $(ETHERSCAN_API_KEY)

# =============================================================================
# Help
# =============================================================================

help:
	@echo "Available commands:"
	@echo ""
	@echo "  make build               - Build the project"
	@echo "  make test                - Run tests with gas report"
	@echo "  make clean               - Clean build artifacts"
	@echo ""
	@echo "  Ethereum Deployment:"
	@echo "  make deploy-eth-mainnet  - Deploy to Ethereum Mainnet"
	@echo "  make deploy-eth-sepolia - Deploy to Ethereum Sepolia testnet"
	@echo ""
	@echo "  TRON Deployment:"
	@echo "  make deploy-tron-mainnet - Deploy to TRON Mainnet"
	@echo "  make deploy-tron-nile   - Deploy to TRON Nile testnet"
	@echo ""
	@echo "  Verification:"
	@echo "  make verify-eth-mainnet  CONTRACT_ADDRESS=0x... CONTRACT_NAME=MainVerifier"
	@echo ""
	@echo "Setup:"
	@echo "  1. cp .env.example .env"
	@echo "  2. Edit .env with your PRIVATE_KEY and RPC URLs"
	@echo ""
	@echo "Environment variables (from .env):"
	@echo "  PRIVATE_KEY          - Deployer private key"
	@echo "  ETH_MAINNET_RPC_URL  - Ethereum Mainnet RPC URL"
	@echo "  ETH_SEPOLIA_RPC_URL  - Ethereum Sepolia RPC URL"
	@echo "  TRON_MAINNET_RPC_URL - TRON Mainnet RPC URL"
	@echo "  TRON_NILE_RPC_URL   - TRON Nile RPC URL"
	@echo "  ETHERSCAN_API_KEY    - Etherscan API key (for verification)"
