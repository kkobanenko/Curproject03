.PHONY: help install test lint format clean docker-up docker-down docker-logs

# Переменные
PYTHON = python3
PIP = pip3
DOCKER_COMPOSE = docker-compose

# Цвета для вывода
GREEN = \033[0;32m
YELLOW = \033[1;33m
RED = \033[0;31m
NC = \033[0m # No Color

help: ## Показать справку
	@echo "$(GREEN)Доступные команды:$(NC)"
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(YELLOW)%-20s$(NC) %s\n", $$1, $$2}'

install: ## Установить зависимости
	@echo "$(GREEN)Установка зависимостей...$(NC)"
	$(PIP) install -r requirements.txt
	@echo "$(GREEN)Установка pre-commit hooks...$(NC)"
	pre-commit install

test: ## Запустить тесты
	@echo "$(GREEN)Запуск тестов...$(NC)"
	$(PYTHON) -m pytest tests/ -v --cov=src --cov-report=html

test-unit: ## Запустить только модульные тесты
	@echo "$(GREEN)Запуск модульных тестов...$(NC)"
	$(PYTHON) -m pytest tests/unit/ -v

test-integration: ## Запустить интеграционные тесты
	@echo "$(GREEN)Запуск интеграционных тестов...$(NC)"
	$(PYTHON) -m pytest tests/integration/ -v

test-e2e: ## Запустить E2E тесты
	@echo "$(GREEN)Запуск E2E тестов...$(NC)"
	$(PYTHON) -m pytest tests/e2e/ -v

lint: ## Проверить код линтерами
	@echo "$(GREEN)Проверка кода...$(NC)"
	flake8 src/ tests/
	mypy src/
	bandit -r src/

format: ## Форматировать код
	@echo "$(GREEN)Форматирование кода...$(NC)"
	black src/ tests/
	isort src/ tests/

docker-up: ## Запустить Docker сервисы
	@echo "$(GREEN)Запуск Docker сервисов...$(NC)"
	$(DOCKER_COMPOSE) up -d

docker-down: ## Остановить Docker сервисы
	@echo "$(GREEN)Остановка Docker сервисов...$(NC)"
	$(DOCKER_COMPOSE) down

docker-logs: ## Показать логи Docker сервисов
	@echo "$(GREEN)Логи Docker сервисов:$(NC)"
	$(DOCKER_COMPOSE) logs -f

docker-clean: ## Очистить Docker (удалить контейнеры и volumes)
	@echo "$(RED)Очистка Docker...$(NC)"
	$(DOCKER_COMPOSE) down -v --remove-orphans

clean: ## Очистить временные файлы
	@echo "$(GREEN)Очистка временных файлов...$(NC)"
	find . -type f -name "*.pyc" -delete
	find . -type d -name "__pycache__" -delete
	find . -type d -name "*.egg-info" -exec rm -rf {} +
	rm -rf .pytest_cache/
	rm -rf .mypy_cache/
	rm -rf htmlcov/
	rm -rf .coverage

setup: ## Настройка проекта с нуля
	@echo "$(GREEN)Настройка проекта...$(NC)"
	$(MAKE) install
	$(MAKE) docker-up
	@echo "$(GREEN)Проект настроен!$(NC)"
	@echo "$(YELLOW)Доступные сервисы:$(NC)"
	@echo "  - Streamlit UI: http://localhost:8503"
	@echo "  - Superset: http://localhost:8891"
	@echo "  - PostgreSQL: localhost:5435"
	@echo "  - ClickHouse: localhost:8126"
	@echo "  - Redis: localhost:6382"

dev: ## Запустить в режиме разработки
	@echo "$(GREEN)Запуск в режиме разработки...$(NC)"
	$(MAKE) docker-up
	@echo "$(GREEN)Запуск Streamlit...$(NC)"
	streamlit run src/ui/app.py --server.port 8503

check: ## Проверить качество кода
	@echo "$(GREEN)Проверка качества кода...$(NC)"
	$(MAKE) format
	$(MAKE) lint
	$(MAKE) test

pre-commit: ## Запустить pre-commit на всех файлах
	@echo "$(GREEN)Запуск pre-commit...$(NC)"
	pre-commit run --all-files

migrate: ## Запустить миграции БД
	@echo "$(GREEN)Запуск миграций...$(NC)"
	# TODO: Добавить команды для миграций PostgreSQL и ClickHouse

seed: ## Заполнить БД тестовыми данными
	@echo "$(GREEN)Заполнение БД тестовыми данными...$(NC)"
	# TODO: Добавить команды для заполнения тестовыми данными

monitor: ## Мониторинг сервисов
	@echo "$(GREEN)Статус сервисов:$(NC)"
	@echo "$(YELLOW)PostgreSQL:$(NC)"
	@curl -s http://localhost:5435 || echo "Недоступен"
	@echo "$(YELLOW)ClickHouse:$(NC)"
	@curl -s http://localhost:8126/ping || echo "Недоступен"
	@echo "$(YELLOW)Redis:$(NC)"
	@redis-cli -h localhost -p 6382 ping || echo "Недоступен"
	@echo "$(YELLOW)Superset:$(NC)"
	@curl -s http://localhost:8891/health || echo "Недоступен"
