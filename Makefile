# Makefile for Foundry project

.PHONY: build test deploy clean

# Build the project
build:
	@echo "Building project..."
	@forge build -q

# Run tests
test:
	@echo "Running tests..."
	@forge test --gas-report

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	@rm -rf out

# Show help
help:
	@echo "Available commands:"
	@echo "  make build    - Build the project"
	@echo "  make test     - Run tests"
	@echo "  make clean    - Clean build artifacts"
	@echo "  make help     - Show this help message"
