# Руководство по разработке

## Правила коммитов

Используем [Conventional Commits](https://www.conventionalcommits.org/):

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

### Типы коммитов
- `feat`: новая функциональность
- `fix`: исправление багов
- `docs`: изменения в документации
- `style`: форматирование кода
- `refactor`: рефакторинг кода
- `test`: добавление тестов
- `chore`: обновление зависимостей, конфигурации

### Примеры
```
feat(adapters): add EIS Zakupki adapter
fix(ui): resolve pagination issue in Task 1 table
docs: update README with new deployment instructions
test(e2e): add Playwright tests for data harvesting
```

## Структура проекта

```
src/
├── adapters/          # MCP Playwright адаптеры для источников данных
├── models/           # Модели данных и схемы
├── services/         # Бизнес-логика и сервисы
├── ui/              # Streamlit приложение
└── utils/           # Утилиты и хелперы

config/              # Конфигурационные файлы
tests/               # Тесты
├── unit/           # Модульные тесты
├── integration/    # Интеграционные тесты
└── e2e/           # End-to-end тесты

migrations/         # Миграции БД
artifacts/          # Артефакты тестирования
```

## Процесс разработки

### 1. Создание новой функциональности
```bash
# Создать ветку
git checkout -b feat/new-feature

# Разработка
# ...

# Тестирование
pytest tests/
flake8 src/
black src/

# Коммит
git add .
git commit -m "feat(scope): description"

# Пуш
git push origin feat/new-feature
```

### 2. Code Review
- Все изменения проходят через Pull Request
- Обязательные проверки: тесты, линтеры, документация
- Минимум один ревьюер должен одобрить изменения

### 3. Тестирование
- Модульные тесты для всех новых функций
- Интеграционные тесты для API и БД
- E2E тесты для критических пользовательских сценариев

## Стандарты кода

### Python
- PEP 8 для стиля кода
- Type hints для всех функций
- Docstrings для всех публичных методов
- Максимальная длина строки: 88 символов (black)

### Конфигурация
- Все настройки через переменные окружения
- Конфигурационные файлы в JSON формате
- Никакого хардкода секретов

### База данных
- Все изменения через миграции
- Именование таблиц в snake_case
- Индексы для часто используемых полей

## Мониторинг и логирование

### Логирование
```python
import logging

logger = logging.getLogger(__name__)
logger.info("Operation completed", extra={"context": "harvesting"})
```

### Метрики
- Время выполнения операций
- Количество обработанных записей
- Ошибки и их типы
- Использование ресурсов

## Безопасность

### Работа с данными
- Только открытые данные
- Соблюдение robots.txt
- Rate limiting для всех запросов
- Логирование всех операций

### Конфигурация
- Секреты только в переменных окружения
- .env файл в .gitignore
- Примеры конфигурации без реальных данных

## Деплой

### Локальная разработка
```bash
docker-compose up -d
streamlit run src/ui/app.py
```

### Продакшн
- Использование Docker Compose
- Переменные окружения через CI/CD
- Мониторинг через логи и метрики

## Troubleshooting

### Частые проблемы
1. **Проблемы с подключением к БД**: проверить порты и переменные окружения
2. **Ошибки Playwright**: обновить браузеры `playwright install`
3. **Проблемы с памятью**: увеличить лимиты в docker-compose

### Логи
- Логи приложения: `docker-compose logs app`
- Логи БД: `docker-compose logs postgresql`
- Логи ClickHouse: `docker-compose logs clickhouse`
