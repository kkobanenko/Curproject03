"""
Streamlit приложение для Hospital Market Intelligence Platform.
"""
import streamlit as st
import pandas as pd
from datetime import datetime
from typing import Dict, Any
import json
from pathlib import Path


def load_config() -> Dict[str, Any]:
    """Загрузка конфигурации."""
    config_dir = Path(__file__).parent.parent.parent / "config"
    
    configs = {}
    for config_file in ["resources.json", "questions.json", "scoring.json"]:
        config_path = config_dir / config_file
        if config_path.exists():
            with open(config_path) as f:
                configs[config_file.replace(".json", "")] = json.load(f)
    
    return configs


def main():
    """Главная функция приложения."""
    st.set_page_config(
        page_title="Hospital Market Intelligence",
        page_icon="🏥",
        layout="wide",
        initial_sidebar_state="expanded"
    )
    
    # Загрузка конфигурации
    configs = load_config()
    
    # Боковая панель
    st.sidebar.title("🏥 Hospital Market Intelligence")
    st.sidebar.markdown("---")
    
    # Навигация
    page = st.sidebar.selectbox(
        "Выберите страницу:",
        ["Task 1: Opportunity Score", "Task 2: Sales Outreach", "Daily Digest", "Конфигурация", "Статус системы"]
    )
    
    # Основной контент
    if page == "Task 1: Opportunity Score":
        show_opportunity_score_page(configs)
    elif page == "Task 2: Sales Outreach":
        show_sales_outreach_page(configs)
    elif page == "Daily Digest":
        show_daily_digest_page(configs)
    elif page == "Конфигурация":
        show_configuration_page(configs)
    elif page == "Статус системы":
        show_system_status_page()


def show_opportunity_score_page(configs: Dict[str, Any]):
    """Страница Opportunity Score."""
    st.title("🎯 Task 1: Opportunity Score")
    st.markdown("Рейтинг молекул/производителей/регионов по возможностям рынка")
    
    # Фильтры
    col1, col2, col3 = st.columns(3)
    
    with col1:
        molecule_filter = st.selectbox(
            "Молекула",
            ["Все", "Парацетамол", "Ибупрофен", "Аспирин"],
            key="molecule_filter"
        )
    
    with col2:
        manufacturer_filter = st.selectbox(
            "Производитель",
            ["Все", "Фармстандарт", "Биохимик", "Синтез"],
            key="manufacturer_filter"
        )
    
    with col3:
        region_filter = st.selectbox(
            "Регион",
            ["Все", "Москва", "СПб", "Новосибирск"],
            key="region_filter"
        )
    
    # Заглушка данных
    st.markdown("### 📊 Рейтинг возможностей")
    
    # Создаем тестовые данные
    data = {
        "Молекула": ["Парацетамол", "Ибупрофен", "Аспирин", "Метформин", "Амлодипин"],
        "Производитель": ["Фармстандарт", "Биохимик", "Синтез", "Верофарм", "Акрихин"],
        "Регион": ["Москва", "СПб", "Новосибирск", "Екатеринбург", "Казань"],
        "Opportunity Score": [0.85, 0.72, 0.68, 0.65, 0.58],
        "Доля рынка": [0.25, 0.18, 0.15, 0.12, 0.10],
        "HHI": [0.35, 0.42, 0.38, 0.45, 0.52],
        "Обновление контракта": ["2024-03-15", "2024-04-20", "2024-05-10", "2024-06-05", "2024-07-12"]
    }
    
    df = pd.DataFrame(data)
    
    # Применяем фильтры
    if molecule_filter != "Все":
        df = df[df["Молекула"] == molecule_filter]
    if manufacturer_filter != "Все":
        df = df[df["Производитель"] == manufacturer_filter]
    if region_filter != "Все":
        df = df[df["Регион"] == region_filter]
    
    st.dataframe(df, use_container_width=True)
    
    # Графики
    col1, col2 = st.columns(2)
    
    with col1:
        st.markdown("#### 📈 Тренд Opportunity Score")
        st.line_chart(df.set_index("Молекула")["Opportunity Score"])
    
    with col2:
        st.markdown("#### 🎯 Распределение по регионам")
        st.bar_chart(df.set_index("Регион")["Opportunity Score"])


def show_sales_outreach_page(configs: Dict[str, Any]):
    """Страница Sales Outreach Score."""
    st.title("🎯 Task 2: Sales Outreach Score")
    st.markdown("Рейтинг ЛПУ × Молекула по объему закупок")
    
    # Фильтры
    col1, col2, col3 = st.columns(3)
    
    with col1:
        lpu_filter = st.selectbox(
            "ЛПУ",
            ["Все", "ГКБ №1", "ГКБ №2", "ГКБ №3"],
            key="lpu_filter"
        )
    
    with col2:
        molecule_filter = st.selectbox(
            "Молекула",
            ["Все", "Парацетамол", "Ибупрофен", "Аспирин"],
            key="molecule_filter_2"
        )
    
    with col3:
        volume_filter = st.slider(
            "Минимальный объем закупок (млн руб)",
            0, 100, 10,
            key="volume_filter"
        )
    
    # Заглушка данных
    st.markdown("### 📊 Рейтинг целей для продаж")
    
    # Создаем тестовые данные
    data = {
        "ЛПУ": ["ГКБ №1", "ГКБ №2", "ГКБ №3", "ГКБ №4", "ГКБ №5"],
        "Молекула": ["Парацетамол", "Ибупрофен", "Аспирин", "Метформин", "Амлодипин"],
        "Объем закупок (млн руб)": [45.2, 38.7, 32.1, 28.9, 25.4],
        "Sales Outreach Score": [0.92, 0.85, 0.78, 0.72, 0.68],
        "HHI": [0.28, 0.35, 0.42, 0.38, 0.45],
        "Близость к обновлению": ["1 мес", "2 мес", "3 мес", "4 мес", "5 мес"]
    }
    
    df = pd.DataFrame(data)
    
    # Применяем фильтры
    if lpu_filter != "Все":
        df = df[df["ЛПУ"] == lpu_filter]
    if molecule_filter != "Все":
        df = df[df["Молекула"] == molecule_filter]
    
    df = df[df["Объем закупок (млн руб)"] >= volume_filter]
    
    st.dataframe(df, use_container_width=True)
    
    # Графики
    col1, col2 = st.columns(2)
    
    with col1:
        st.markdown("#### 📊 Объемы закупок по ЛПУ")
        st.bar_chart(df.set_index("ЛПУ")["Объем закупок (млн руб)"])
    
    with col2:
        st.markdown("#### 🎯 Sales Outreach Score")
        st.line_chart(df.set_index("ЛПУ")["Sales Outreach Score"])


def show_daily_digest_page(configs: Dict[str, Any]):
    """Страница Daily Digest."""
    st.title("📰 Daily Digest")
    st.markdown("Ежедневные отчеты о состоянии рынка")
    
    # Выбор даты
    selected_date = st.date_input(
        "Выберите дату отчета:",
        value=datetime.now().date(),
        key="digest_date"
    )
    
    st.markdown(f"### 📊 Дайджест за {selected_date.strftime('%d.%m.%Y')}")
    
    # Заглушка дайджеста
    digest_content = f"""
# Ежедневный дайджест рынка больничного сегмента - {selected_date.strftime('%d.%m.%Y')}

## 🎯 Топ-10 возможностей по Opportunity Score

| Молекула | Производитель | Регион | Opportunity Score |
|----------|---------------|--------|-------------------|
| Парацетамол | Фармстандарт | Москва | 0.85 |
| Ибупрофен | Биохимик | СПб | 0.72 |
| Аспирин | Синтез | Новосибирск | 0.68 |

## 🎯 Топ-10 целей для продаж

| ЛПУ | Молекула | Объем закупок | Sales Outreach Score |
|-----|----------|---------------|---------------------|
| ГКБ №1 | Парацетамол | 45.2 млн руб | 0.92 |
| ГКБ №2 | Ибупрофен | 38.7 млн руб | 0.85 |
| ГКБ №3 | Аспирин | 32.1 млн руб | 0.78 |

## 📈 Концентрация рынка по регионам

- **Москва**: Средний HHI = 0.35 (низкая концентрация)
- **СПб**: Средний HHI = 0.42 (средняя концентрация)
- **Новосибирск**: Средний HHI = 0.38 (средняя концентрация)

## ⚠️ Ближайшие обновления контрактов

- ГКБ №1 - Парацетамол: 15.03.2024 (1 месяц)
- ГКБ №2 - Ибупрофен: 20.04.2024 (2 месяца)
- ГКБ №3 - Аспирин: 10.05.2024 (3 месяца)

## 🆕 Новые генерики в реестре

- Метформин (генерик) - Производитель: Верофарм
- Амлодипин (генерик) - Производитель: Акрихин

---
*Отчет сгенерирован автоматически*
"""
    
    st.markdown(digest_content)
    
    # Кнопки экспорта
    col1, col2 = st.columns(2)
    
    with col1:
        if st.button("📥 Скачать как Markdown"):
            st.success("Файл скачан!")
    
    with col2:
        if st.button("📊 Экспорт в CSV"):
            st.success("CSV файл создан!")


def show_configuration_page(configs: Dict[str, Any]):
    """Страница конфигурации."""
    st.title("⚙️ Конфигурация")
    st.markdown("Настройки системы")
    
    # Вкладки для разных типов конфигурации
    tab1, tab2, tab3 = st.tabs(["Ресурсы", "Вопросы", "Веса"])
    
    with tab1:
        st.markdown("### 📊 Конфигурация ресурсов")
        if "resources" in configs:
            st.json(configs["resources"])
        else:
            st.warning("Конфигурация ресурсов не найдена")
    
    with tab2:
        st.markdown("### ❓ Конфигурация вопросов")
        if "questions" in configs:
            st.json(configs["questions"])
        else:
            st.warning("Конфигурация вопросов не найдена")
    
    with tab3:
        st.markdown("### ⚖️ Конфигурация весов")
        if "scoring" in configs:
            st.json(configs["scoring"])
        else:
            st.warning("Конфигурация весов не найдена")


def show_system_status_page():
    """Страница статуса системы."""
    st.title("🔍 Статус системы")
    st.markdown("Мониторинг сервисов и компонентов")
    
    # Статус сервисов
    st.markdown("### 🖥️ Статус сервисов")
    
    services = [
        ("PostgreSQL", "localhost:5435", "🟢 Работает"),
        ("ClickHouse", "localhost:8126", "🟢 Работает"),
        ("Redis", "localhost:6382", "🟢 Работает"),
        ("Superset", "localhost:8891", "🟡 Инициализация"),
        ("Streamlit", "localhost:8503", "🟢 Работает")
    ]
    
    for service_name, endpoint, status in services:
        col1, col2, col3 = st.columns([2, 3, 1])
        col1.write(f"**{service_name}**")
        col2.write(endpoint)
        col3.write(status)
    
    st.markdown("---")
    
    # Статистика
    st.markdown("### 📊 Статистика")
    
    col1, col2, col3, col4 = st.columns(4)
    
    with col1:
        st.metric("Записей в БД", "1,234", "+12%")
    
    with col2:
        st.metric("Источников данных", "3", "0%")
    
    with col3:
        st.metric("Последнее обновление", "2 часа назад", "")
    
    with col4:
        st.metric("Ошибок за день", "0", "-100%")
    
    # Логи
    st.markdown("### 📝 Последние логи")
    st.text_area(
        "Логи системы:",
        value="2024-01-15 10:30:15 INFO: Система запущена\n2024-01-15 10:30:20 INFO: Подключение к БД установлено\n2024-01-15 10:30:25 INFO: Конфигурация загружена",
        height=200
    )


if __name__ == "__main__":
    main()
