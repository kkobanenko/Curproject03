"""
Тесты для загрузки конфигурационных файлов.
"""
import json
import pytest
from pathlib import Path
from typing import Dict, Any


class TestConfigLoading:
    """Тесты для загрузки конфигурации."""
    
    def test_resources_config_structure(self, config_dir: Path):
        """Тест структуры конфигурации ресурсов."""
        config_file = config_dir / "resources.json"
        assert config_file.exists(), "Файл resources.json должен существовать"
        
        with open(config_file) as f:
            config = json.load(f)
        
        # Проверяем обязательные поля
        assert "resources" in config, "Должно быть поле 'resources'"
        assert "global_settings" in config, "Должно быть поле 'global_settings'"
        
        # Проверяем структуру ресурсов
        resources = config["resources"]
        assert isinstance(resources, list), "resources должно быть списком"
        
        for resource in resources:
            assert "id" in resource, "Каждый ресурс должен иметь id"
            assert "name" in resource, "Каждый ресурс должен иметь name"
            assert "base_url" in resource, "Каждый ресурс должен иметь base_url"
            assert "adapter" in resource, "Каждый ресурс должен иметь adapter"
            assert "enabled" in resource, "Каждый ресурс должен иметь enabled"
    
    def test_questions_config_structure(self, config_dir: Path):
        """Тест структуры конфигурации вопросов."""
        config_file = config_dir / "questions.json"
        assert config_file.exists(), "Файл questions.json должен существовать"
        
        with open(config_file) as f:
            config = json.load(f)
        
        # Проверяем обязательные поля
        assert "questions" in config, "Должно быть поле 'questions'"
        assert "digest_settings" in config, "Должно быть поле 'digest_settings'"
        
        # Проверяем структуру вопросов
        questions = config["questions"]
        assert isinstance(questions, list), "questions должно быть списком"
        
        for question in questions:
            assert "id" in question, "Каждый вопрос должен иметь id"
            assert "title" in question, "Каждый вопрос должен иметь title"
            assert "query_template" in question, "Каждый вопрос должен иметь query_template"
            assert "enabled" in question, "Каждый вопрос должен иметь enabled"
    
    def test_scoring_config_structure(self, config_dir: Path):
        """Тест структуры конфигурации весов."""
        config_file = config_dir / "scoring.json"
        assert config_file.exists(), "Файл scoring.json должен существовать"
        
        with open(config_file) as f:
            config = json.load(f)
        
        # Проверяем обязательные поля
        assert "opportunity_score" in config, "Должно быть поле 'opportunity_score'"
        assert "sales_outreach_score" in config, "Должно быть поле 'sales_outreach_score'"
        
        # Проверяем структуру opportunity_score
        opp_score = config["opportunity_score"]
        assert "weights" in opp_score, "opportunity_score должно иметь weights"
        assert "thresholds" in opp_score, "opportunity_score должно иметь thresholds"
        
        # Проверяем веса
        weights = opp_score["weights"]
        total_weight = sum(w["value"] for w in weights.values())
        assert abs(total_weight - 1.0) < 0.01, f"Сумма весов должна быть 1.0, получено {total_weight}"
    
    def test_config_files_are_valid_json(self, config_dir: Path):
        """Тест что все конфигурационные файлы являются валидным JSON."""
        config_files = ["resources.json", "questions.json", "scoring.json"]
        
        for filename in config_files:
            config_file = config_dir / filename
            assert config_file.exists(), f"Файл {filename} должен существовать"
            
            try:
                with open(config_file) as f:
                    json.load(f)
            except json.JSONDecodeError as e:
                pytest.fail(f"Файл {filename} содержит невалидный JSON: {e}")
    
    def test_required_resources_exist(self, config_dir: Path):
        """Тест что все необходимые ресурсы присутствуют в конфигурации."""
        config_file = config_dir / "resources.json"
        
        with open(config_file) as f:
            config = json.load(f)
        
        resources = config["resources"]
        resource_ids = [r["id"] for r in resources]
        
        # Проверяем наличие основных ресурсов
        required_resources = ["eis_zakupki", "grls", "egrul"]
        for resource_id in required_resources:
            assert resource_id in resource_ids, f"Ресурс {resource_id} должен быть в конфигурации"
    
    def test_required_questions_exist(self, config_dir: Path):
        """Тест что все необходимые вопросы присутствуют в конфигурации."""
        config_file = config_dir / "questions.json"
        
        with open(config_file) as f:
            config = json.load(f)
        
        questions = config["questions"]
        question_ids = [q["id"] for q in questions]
        
        # Проверяем наличие основных вопросов
        required_questions = ["top_opportunities", "top_sales_targets", "market_concentration"]
        for question_id in required_questions:
            assert question_id in question_ids, f"Вопрос {question_id} должен быть в конфигурации"
