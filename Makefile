.PHONY: help build test clean db-up db-down db-logs provision install-podman start-podman

# Default target
help:
	@echo "Available commands:"
	@echo "  provision    - Install and start all requirements (Podman + databases)"
	@echo "  install-podman - Install Podman (macOS)"
	@echo "  start-podman   - Start Podman machine"
	@echo "  db-up         - Start database containers"
	@echo "  db-down       - Stop and remove database containers"
	@echo "  db-logs       - Show database container logs"
	@echo "  build         - Build both services"
	@echo "  test          - Run tests for both services"
	@echo "  clean         - Clean build artifacts"
	@echo "  help          - Show this help message"

# Provision commands
provision: install-podman start-podman db-up
	@echo "Provisioning complete! Databases are running."

install-podman:
	@echo "Installing Podman and compose provider on macOS..."
	@if ! command -v podman &> /dev/null; then \
		if command -v brew &> /dev/null; then \
			brew install podman; \
		else \
			echo "Please install Homebrew first: https://brew.sh/"; \
			exit 1; \
		fi; \
	else \
		echo "Podman is already installed"; \
	fi
	@echo "Installing podman-compose..."
	@if ! command -v podman-compose &> /dev/null; then \
		if command -v pip3 &> /dev/null; then \
			pip3 install podman-compose; \
		elif command -v pip &> /dev/null; then \
			pip install podman-compose; \
		else \
			echo "Installing pip3 first..."; \
			brew install python3; \
			pip3 install podman-compose; \
		fi; \
	else \
		echo "podman-compose is already installed"; \
	fi

start-podman:
	@echo "Starting Podman machine..."
	@if ! podman machine list | grep -q "Currently running"; then \
		podman machine init; \
		podman machine start; \
	else \
		echo "Podman machine is already running"; \
	fi

# Database commands
db-up:
	podman-compose up -d

db-down:
	podman-compose down

db-logs:
	podman-compose logs -f

# Build commands
build:
	./gradlew build

test:
	./gradlew test

# Clean commands
clean:
	./gradlew clean

# Service-specific commands
build-resource:
	./gradlew :resource-service:build

build-song:
	./gradlew :song-service:build

test-resource:
	./gradlew :resource-service:test

test-song:
	./gradlew :song-service:test

run-resource:
	./gradlew :resource-service:bootRun

run-song:
	./gradlew :song-service:bootRun
