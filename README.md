# Hospital Market Intelligence Platform

Платформа для анализа рынка больничного сегмента на основе открытых данных с использованием MCP Playwright для сбора данных, ClickHouse для аналитики, PostgreSQL для метаданных, Streamlit для UI и Superset для дашбордов.

## 🚀 Быстрый старт

### Предварительные требования
- Docker и Docker Compose
- Python 3.9+
- Node.js 18+ (для Playwright)

### Запуск платформы
```bash
# Клонировать репозиторий
git clone <repository-url>
cd Curproject03

# Скопировать переменные окружения
cp .env.example .env

# Запустить все сервисы
docker-compose up -d

# Установить зависимости Python
pip install -r requirements.txt

# Запустить Streamlit приложение
streamlit run src/ui/app.py --server.port 8503
```

### Доступные сервисы
- **Streamlit UI**: http://localhost:8503
- **Superset**: http://localhost:8891
- **PostgreSQL**: localhost:5435
- **ClickHouse**: localhost:8126
- **Redis**: localhost:6382

## 📋 Функциональность

### Task 1: Opportunity Score
Рейтинг молекул/производителей/регионов по возможностям рынка с учетом:
- Доли рынка и трендов
- Концентрации поставщиков (HHI)
- Окончания контрактов
- Регуляторных изменений

### Task 2: Sales Outreach Score  
Рейтинг ЛПУ × Молекула по объему закупок за последние 12 месяцев с учетом:
- Объема закупок
- Интенсивности конкуренции
- Близости к обновлению тендеров

### Daily Digest
Ежедневные отчеты с ответами на конфигурируемые вопросы о состоянии рынка.

## 🏗️ Архитектура

```
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   MCP Playwright │    │   PostgreSQL    │    │   ClickHouse    │
│   Adapters       │───▶│   (Metadata)     │───▶│   (Analytics)    │
└─────────────────┘    └─────────────────┘    └─────────────────┘
         │                       │                       │
         ▼                       ▼                       ▼
┌─────────────────┐    ┌─────────────────┐    ┌─────────────────┐
│   Streamlit UI   │    │   Superset      │    │   Daily Digest  │
│   (Rankings)     │    │   (Dashboards)   │    │   (Reports)     │
└─────────────────┘    └─────────────────┘    └─────────────────┘
```

## 📊 Источники данных
- **EIS Zakupki**: Государственные закупки и тендеры
- **GRLS**: Государственный реестр лекарственных средств
- **EGRUL**: Единый государственный реестр юридических лиц

## 🔧 Конфигурация
Все настройки хранятся в папке `config/`:
- `resources.json` - список источников данных
- `questions.json` - вопросы для ежедневного дайджеста
- `scoring.json` - веса для вычисления рейтингов

## 🧪 Тестирование
```bash
# Запуск всех тестов
pytest

# E2E тесты с Playwright
pytest tests/e2e/

# Запуск линтеров
flake8 src/
black src/
```

## 📝 Разработка
См. [CONTRIBUTING.md](CONTRIBUTING.md) для правил разработки и коммитов.

## 📄 Лицензия
MIT License
