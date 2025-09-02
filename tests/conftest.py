"""
Конфигурация pytest и общие фикстуры.
"""
import pytest
import os
import tempfile
from pathlib import Path
from typing import Dict, Any


@pytest.fixture(scope="session")
def test_data_dir() -> Path:
    """Директория с тестовыми данными."""
    return Path(__file__).parent / "data"


@pytest.fixture(scope="session")
def config_dir() -> Path:
    """Директория с конфигурационными файлами."""
    return Path(__file__).parent.parent / "config"


@pytest.fixture
def sample_resources_config() -> Dict[str, Any]:
    """Пример конфигурации ресурсов для тестов."""
    return {
        "resources": [
            {
                "id": "test_resource",
                "name": "Test Resource",
                "base_url": "https://example.com",
                "adapter": "TestAdapter",
                "enabled": True,
                "priority": 1
            }
        ],
        "global_settings": {
            "default_timeout": 30000,
            "retry_attempts": 3
        }
    }


@pytest.fixture
def sample_questions_config() -> Dict[str, Any]:
    """Пример конфигурации вопросов для тестов."""
    return {
        "questions": [
            {
                "id": "test_question",
                "title": "Test Question",
                "query_template": "SELECT * FROM test_table LIMIT 10",
                "enabled": True,
                "priority": 1
            }
        ]
    }


@pytest.fixture
def sample_scoring_config() -> Dict[str, Any]:
    """Пример конфигурации весов для тестов."""
    return {
        "opportunity_score": {
            "weights": {
                "market_share": {"value": 0.3},
                "hhi": {"value": 0.2}
            }
        }
    }


@pytest.fixture
def temp_file() -> str:
    """Временный файл для тестов."""
    with tempfile.NamedTemporaryFile(delete=False) as f:
        temp_path = f.name
    yield temp_path
    os.unlink(temp_path)


@pytest.fixture
def mock_env_vars(monkeypatch):
    """Мокает переменные окружения для тестов."""
    env_vars = {
        "POSTGRES_HOST": "localhost",
        "POSTGRES_PORT": "5435",
        "CLICKHOUSE_HOST": "localhost", 
        "CLICKHOUSE_PORT": "8126",
        "REDIS_HOST": "localhost",
        "REDIS_PORT": "6382",
        "APP_ENV": "test"
    }
    
    for key, value in env_vars.items():
        monkeypatch.setenv(key, value)
    
    return env_vars
