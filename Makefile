# Makefile for Odoo 18 Docker Project
# Based on best practices for Docker Compose management

MAIN_DIR := $(shell pwd)
CONFIG_DIR := $(MAIN_DIR)/config
ADDONS_DIR := $(MAIN_DIR)/addons
LOGS_DIR := $(MAIN_DIR)/logs
TMP_DIR := $(MAIN_DIR)/tmp

PROJECT_NAME := odoo18
COMPOSE_FILE := docker-compose.yml
ODOO_DB := postgres

DATE := $(shell date '+%Y-%m-%d_%H-%M-%S')

# Colors for output
GREEN := \033[32m
YELLOW := \033[33m
RED := \033[31m
BLUE := \033[34m
BOLD := \033[1m
NC := \033[0m # No Color

.DEFAULT_GOAL := help

# DESC: Displays this help message
help:
	@echo "$(BOLD)Odoo 18 Docker Management$(NC)"
	@echo "=========================="
	@echo ""
	@echo "$(BOLD)Available commands:$(NC)"
	@echo ""
	@grep -B1 -E '^[a-zA-Z0-9_-]+:$$' $(MAKEFILE_LIST) | \
	grep -E '(^# DESC:|^[a-zA-Z0-9_-]+:$$)' | \
	sed 'N;s/# DESC: \(.*\)\n\([a-zA-Z0-9_-]*\):/\2: \1/' | \
	awk -F': ' '{printf "$(BLUE)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""
	@echo "$(BOLD)Quick examples:$(NC)"
	@echo "  make start             # Start all services"
	@echo "  make rm && make start  # Complete restart"
	@echo "  make logs              # View logs"
	@echo "  make help              # Show this help"

# DESC: Start all services (Odoo, PostgreSQL, pgAdmin)
start:
	@echo "$(GREEN)🚀 Starting Odoo 18 services...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) up -d
	@echo "$(GREEN)✅ Services started successfully!$(NC)"
	@echo ""
	@echo "$(BOLD)Access URLs:$(NC)"
	@echo "  🌐 Odoo:    http://localhost:8069"
	@echo "  🗄️  pgAdmin: http://localhost:8080"
	@echo ""
	@make status

# DESC: Stop all services
stop:
	@echo "$(YELLOW)⏹️  Stopping all services...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) stop
	@echo "$(GREEN)✅ All services stopped$(NC)"

# DESC: Restart all services
restart: stop start

# DESC: Build or rebuild the Odoo image
build:
	@echo "$(BLUE)🔨 Building Odoo image...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) build --no-cache
	@echo "$(GREEN)✅ Build completed$(NC)"

# DESC: Show status of all containers
status:
	@echo "$(BOLD)📊 Container Status:$(NC)"
	@docker-compose -f $(COMPOSE_FILE) ps

# DESC: View logs from all services
logs:
	@echo "$(BLUE)📋 Showing logs (Ctrl+C to exit)...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) logs -f

# DESC: View only Odoo logs
logs-odoo:
	@echo "$(BLUE)📋 Showing Odoo logs (Ctrl+C to exit)...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) logs -f web

# DESC: View only PostgreSQL logs
logs-db:
	@echo "$(BLUE)📋 Showing PostgreSQL logs (Ctrl+C to exit)...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) logs -f db

# DESC: Open a bash terminal in the Odoo container
bash:
	@echo "$(BLUE)🔧 Opening bash in Odoo container...$(NC)"
	@docker exec -it $(PROJECT_NAME) bash

# DESC: Open a bash terminal as root in the Odoo container
bash-root:
	@echo "$(BLUE)🔧 Opening bash as root in Odoo container...$(NC)"
	@docker exec -u root -it $(PROJECT_NAME) bash

# DESC: Open a bash terminal in the PostgreSQL container
bash-db:
	@echo "$(BLUE)🔧 Opening bash in PostgreSQL container...$(NC)"
	@docker exec -it $(PROJECT_NAME)_db bash

# DESC: Open Odoo shell (Python REPL with Odoo environment)
shell:
	@echo "$(BLUE)🐍 Opening Odoo shell...$(NC)"
	@docker exec -it $(PROJECT_NAME) odoo shell -d $(ODOO_DB)

# DESC: Connect to PostgreSQL with psql
psql:
	@echo "$(BLUE)🗄️  Connecting to PostgreSQL...$(NC)"
	@docker exec -it $(PROJECT_NAME) psql -h db -U odoo -d $(ODOO_DB)

# DESC: Create a new Odoo module using scaffold
scaffold:
	@read -p "Enter the name of the new module: " module_name; \
	if [ -z "$$module_name" ]; then \
		echo "$(RED)❌ Module name cannot be empty$(NC)"; \
		exit 1; \
	fi; \
	if [ -d "$(ADDONS_DIR)/$$module_name" ]; then \
		echo "$(RED)❌ Module $$module_name already exists$(NC)"; \
		exit 1; \
	fi; \
	echo "$(BLUE)🏗️  Creating module $$module_name...$(NC)"; \
	docker exec $(PROJECT_NAME) odoo scaffold $$module_name /mnt/extra-addons; \
	echo "$(GREEN)✅ Module $$module_name created in addons/$$module_name$(NC)"

# DESC: Update specific modules (comma-separated)
update-modules:
	@read -p "Enter modules to update (comma-separated): " modules; \
	if [ -z "$$modules" ]; then \
		echo "$(RED)❌ No modules specified$(NC)"; \
		exit 1; \
	fi; \
	echo "$(BLUE)🔄 Updating modules: $$modules$(NC)"; \
	docker exec $(PROJECT_NAME) odoo -d $(ODOO_DB) -u $$modules --stop-after-init; \
	echo "$(GREEN)✅ Modules updated successfully$(NC)"

# DESC: Update all installed modules
update-all:
	@echo "$(BLUE)🔄 Updating all modules...$(NC)"
	@docker exec $(PROJECT_NAME) odoo -d $(ODOO_DB) -u all --stop-after-init
	@echo "$(GREEN)✅ All modules updated$(NC)"

# DESC: Install specific modules (comma-separated)
install-modules:
	@read -p "Enter modules to install (comma-separated): " modules; \
	if [ -z "$$modules" ]; then \
		echo "$(RED)❌ No modules specified$(NC)"; \
		exit 1; \
	fi; \
	echo "$(BLUE)📦 Installing modules: $$modules$(NC)"; \
	docker exec $(PROJECT_NAME) odoo -d $(ODOO_DB) -i $$modules --stop-after-init; \
	echo "$(GREEN)✅ Modules installed successfully$(NC)"

# DESC: Create a database backup
backup:
	@echo "$(BLUE)💾 Creating database backup...$(NC)"
	@mkdir -p $(TMP_DIR)
	@docker exec $(PROJECT_NAME)_db pg_dump -U odoo $(ODOO_DB) > $(TMP_DIR)/backup_$(DATE).sql
	@echo "$(GREEN)✅ Backup created: $(TMP_DIR)/backup_$(DATE).sql$(NC)"

# DESC: Restore database from backup
restore:
	@echo "$(YELLOW)⚠️  Available backups:$(NC)"
	@ls -la $(TMP_DIR)/backup_*.sql 2>/dev/null || echo "No backups found in $(TMP_DIR)/"
	@echo ""
	@read -p "Enter backup filename (e.g., backup_2024-01-01_12-00-00.sql): " backup_file; \
	if [ ! -f "$(TMP_DIR)/$$backup_file" ]; then \
		echo "$(RED)❌ Backup file not found: $(TMP_DIR)/$$backup_file$(NC)"; \
		exit 1; \
	fi; \
	echo "$(YELLOW)⚠️  This will overwrite the current database. Continue? [y/N]$(NC)"; \
	read -r confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		echo "$(BLUE)🔄 Restoring database...$(NC)"; \
		docker exec -i $(PROJECT_NAME)_db psql -U odoo -d $(ODOO_DB) < $(TMP_DIR)/$$backup_file; \
		echo "$(GREEN)✅ Database restored from $$backup_file$(NC)"; \
	else \
		echo "$(YELLOW)❌ Restore cancelled$(NC)"; \
	fi

# DESC: View container resource usage
stats:
	@echo "$(BLUE)📊 Container resource usage:$(NC)"
	@docker stats --no-stream --format "table {{.Name}}\t{{.CPUPerc}}\t{{.MemUsage}}\t{{.MemPerc}}\t{{.NetIO}}\t{{.BlockIO}}"

# DESC: Clean up stopped containers and unused images
clean:
	@echo "$(YELLOW)🧹 Cleaning up Docker resources...$(NC)"
	@docker system prune -f
	@echo "$(GREEN)✅ Cleanup completed$(NC)"

# DESC: Remove all containers quickly (keeps data volumes)
rm:
	@echo "$(BLUE)🗑️  Removing containers...$(NC)"
	@docker-compose -f $(COMPOSE_FILE) down
	@echo "$(GREEN)✅ Containers removed (data preserved)$(NC)"

# DESC: Remove all containers (keeps volumes/data) with confirmation
clean-containers:
	@echo "$(YELLOW)⚠️  This will remove all containers but keep data volumes.$(NC)"
	@read -p "Continue? [y/N]: " confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		echo "$(BLUE)🗑️  Removing containers...$(NC)"; \
		docker-compose -f $(COMPOSE_FILE) down; \
		echo "$(GREEN)✅ Containers removed$(NC)"; \
	else \
		echo "$(YELLOW)❌ Operation cancelled$(NC)"; \
	fi

# DESC: Remove all containers and volumes (DESTROYS ALL DATA)
clean-all:
	@echo "$(RED)⚠️  WARNING: This will destroy ALL data including databases!$(NC)"
	@echo "$(RED)This action cannot be undone!$(NC)"
	@read -p "Type 'DELETE' to confirm: " confirm; \
	if [ "$$confirm" = "DELETE" ]; then \
		echo "$(RED)🗑️  Removing all containers and data...$(NC)"; \
		docker-compose -f $(COMPOSE_FILE) down -v; \
		docker system prune -af; \
		echo "$(GREEN)✅ All containers and data removed$(NC)"; \
	else \
		echo "$(YELLOW)❌ Operation cancelled$(NC)"; \
	fi

# DESC: Setup initial environment and create directories
setup:
	@echo "$(BLUE)⚙️  Setting up environment...$(NC)"
	@mkdir -p $(TMP_DIR)
	@chmod 755 $(CONFIG_DIR) $(ADDONS_DIR) $(LOGS_DIR)
	@echo "$(GREEN)✅ Environment setup completed$(NC)"
	@echo "$(YELLOW)💡 Run 'make start' to begin!$(NC)"

# DESC: Show environment information
info:
	@echo "$(BOLD)📋 Environment Information$(NC)"
	@echo "=========================="
	@echo "Project Name:    $(PROJECT_NAME)"
	@echo "Main Directory:  $(MAIN_DIR)"
	@echo "Config Directory: $(CONFIG_DIR)"
	@echo "Addons Directory: $(ADDONS_DIR)"
	@echo "Logs Directory:   $(LOGS_DIR)"
	@echo "Database Name:    $(ODOO_DB)"
	@echo ""
	@echo "$(BOLD)🐳 Docker Information$(NC)"
	@echo "Docker Version:   $$(docker --version 2>/dev/null || echo 'Not installed')"
	@echo "Docker Compose:   $$(docker-compose --version 2>/dev/null || echo 'Not installed')"
	@echo ""
	@if docker-compose -f $(COMPOSE_FILE) ps | grep -q "Up"; then \
		echo "$(GREEN)🟢 Services Status: Running$(NC)"; \
	else \
		echo "$(RED)🔴 Services Status: Stopped$(NC)"; \
	fi

# DESC: Follow Odoo logs in real-time
tail-logs:
	@echo "$(BLUE)📋 Following Odoo logs (Ctrl+C to exit)...$(NC)"
	@docker exec $(PROJECT_NAME) tail -f /var/log/odoo/odoo.log

# DESC: Check service health
health:
	@echo "$(BOLD)🏥 Service Health Check$(NC)"
	@echo "======================"
	@echo -n "Odoo Web:      "
	@if curl -s -f http://localhost:8069/web/health > /dev/null 2>&1; then \
		echo "$(GREEN)✅ Healthy$(NC)"; \
	else \
		echo "$(RED)❌ Unhealthy$(NC)"; \
	fi
	@echo -n "PostgreSQL:    "
	@if docker exec $(PROJECT_NAME)_db pg_isready -U odoo > /dev/null 2>&1; then \
		echo "$(GREEN)✅ Healthy$(NC)"; \
	else \
		echo "$(RED)❌ Unhealthy$(NC)"; \
	fi
	@echo -n "pgAdmin:       "
	@if curl -s -f http://localhost:8080 > /dev/null 2>&1; then \
		echo "$(GREEN)✅ Healthy$(NC)"; \
	else \
		echo "$(RED)❌ Unhealthy$(NC)"; \
	fi

# DESC: Reset Odoo admin password
reset-admin:
	@echo "$(BLUE)🔑 Resetting admin password...$(NC)"
	@read -s -p "Enter new admin password: " password; \
	echo ""; \
	docker exec $(PROJECT_NAME) odoo -d $(ODOO_DB) --db_host db --db_user odoo --db_password odoo_password \
		-c "UPDATE res_users SET password='$$password' WHERE login='admin'"
	@echo "$(GREEN)✅ Admin password updated$(NC)"

# Utility targets (no DESC comments, so they don't appear in help)
.PHONY: help start stop restart build status logs logs-odoo logs-db bash bash-root bash-db shell psql
.PHONY: scaffold update-modules update-all install-modules backup restore stats clean rm clean-containers clean-all
.PHONY: setup info tail-logs health reset-admin