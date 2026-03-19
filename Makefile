# Makefile for Foundry project

.PHONY: build test deploy clean help

# Load environment variables from .env file
ifneq (,$(wildcard .env))
    include .env
    export
endif

# Build the project
build:
	@echo "Building project..."
	@forge build -q

# Run tests
test:
	@echo "Running tests..."
	@forge test --gas-report

# Deploy to Sepolia (reads from .env or environment variables)
# Usage: Edit .env file first, then: make deploy-sepolia
deploy-sepolia:
	@echo "Deploying to Sepolia..."
	@if [ -z "$(PRIVATE_KEY)" ] || [ -z "$(SEPOLIA_RPC_URL)" ]; then \
		echo "ERROR: PRIVATE_KEY and SEPOLIA_RPC_URL must be set in .env file"; \
		echo "Copy .env.example to .env and fill in your values"; \
		exit 1; \
	fi
	@forge script script/DeploySepolia.s.sol:DeploySepolia \
		--rpc-url $(SEPOLIA_RPC_URL) \
		--private-key $(PRIVATE_KEY) \
		--broadcast \
		-vvv

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf out

# Show help
help:
	@echo "Available commands:"
	@echo "  make build           - Build the project"
	@echo "  make test           - Run tests"
	@echo "  make deploy-sepolia - Deploy contracts to Sepolia testnet"
	@echo "  make clean          - Clean build artifacts"
	@echo ""
	@echo "Setup:"
	@echo "  1. cp .env.example .env"
	@echo "  2. Edit .env with your PRIVATE_KEY and SEPOLIA_RPC_URL"
	@echo ""
	@echo "Environment variables (from .env):"
	@echo "  PRIVATE_KEY       - Deployer private key"
	@echo "  SEPOLIA_RPC_URL   - Sepolia RPC URL"
	@echo "  ETHERSCAN_API_KEY - Etherscan API key (optional)"
