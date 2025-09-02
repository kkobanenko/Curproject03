-- Начальная схема ClickHouse для Hospital Market Intelligence Platform
-- Создание таблиц для аналитических данных и фактов

-- Создание базы данных
CREATE DATABASE IF NOT EXISTS hospital_market;

-- Таблица фактов тендеров (основная таблица для аналитики)
CREATE TABLE IF NOT EXISTS hospital_market.tender_facts (
    id UInt64,
    tender_id String,
    lot_id String,
    source_system String,
    buyer_id UInt32,
    buyer_name String,
    buyer_region_id UInt32,
    buyer_region_name String,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    molecule_atc_code String,
    supplier_id UInt32,
    supplier_name String,
    supplier_country String,
    quantity Decimal(15,2),
    unit String,
    unit_price Decimal(15,2),
    total_value Decimal(15,2),
    award_date Date,
    contract_start_date Date,
    contract_end_date Date,
    status String,
    created_at DateTime,
    updated_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(award_date)
ORDER BY (molecule_id, buyer_region_id, award_date)
SETTINGS index_granularity = 8192;

-- Таблица метрик рынка (агрегированные данные)
CREATE TABLE IF NOT EXISTS hospital_market.market_metrics (
    id UInt64,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    region_id UInt32,
    region_name String,
    manufacturer_id UInt32,
    manufacturer_name String,
    period_start Date,
    period_end Date,
    total_volume Decimal(15,2),
    total_value Decimal(15,2),
    tender_count UInt32,
    supplier_count UInt32,
    hhi Decimal(5,4), -- Herfindahl-Hirschman Index
    market_share Decimal(5,4),
    avg_unit_price Decimal(15,2),
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(period_start)
ORDER BY (molecule_id, region_id, period_start)
SETTINGS index_granularity = 8192;

-- Таблица рейтингов Opportunity Score
CREATE TABLE IF NOT EXISTS hospital_market.opportunity_rankings (
    id UInt64,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    manufacturer_id UInt32,
    manufacturer_name String,
    region_id UInt32,
    region_name String,
    opportunity_score Decimal(5,4),
    market_share_component Decimal(5,4),
    hhi_component Decimal(5,4),
    contract_renewal_component Decimal(5,4),
    regulatory_component Decimal(5,4),
    seasonality_component Decimal(5,4),
    calculation_date Date,
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(calculation_date)
ORDER BY (opportunity_score DESC, molecule_id, region_id)
SETTINGS index_granularity = 8192;

-- Таблица рейтингов Sales Outreach Score
CREATE TABLE IF NOT EXISTS hospital_market.sales_outreach_rankings (
    id UInt64,
    lpu_id UInt32,
    lpu_name String,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    awarded_volume Decimal(15,2),
    sales_outreach_score Decimal(5,4),
    volume_component Decimal(5,4),
    competition_component Decimal(5,4),
    renewal_proximity_component Decimal(5,4),
    hhi Decimal(5,4),
    renewal_window_days UInt32,
    calculation_date Date,
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(calculation_date)
ORDER BY (sales_outreach_score DESC, lpu_id, molecule_id)
SETTINGS index_granularity = 8192;

-- Таблица трендов объемов закупок
CREATE TABLE IF NOT EXISTS hospital_market.volume_trends (
    id UInt64,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    region_id UInt32,
    region_name String,
    period_start Date,
    period_end Date,
    current_month_volume Decimal(15,2),
    prev_month_volume Decimal(15,2),
    volume_change_pct Decimal(5,2),
    volume_trend_score Decimal(5,4),
    seasonality_adjustment Decimal(5,4),
    outlier_flag UInt8,
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(period_start)
ORDER BY (molecule_id, region_id, period_start)
SETTINGS index_granularity = 8192;

-- Таблица концентрации рынка (HHI)
CREATE TABLE IF NOT EXISTS hospital_market.market_concentration (
    id UInt64,
    molecule_id UInt32,
    molecule_inn String,
    region_id UInt32,
    region_name String,
    period_start Date,
    period_end Date,
    hhi Decimal(5,4),
    normalized_hhi Decimal(5,4),
    supplier_count UInt32,
    top_supplier_share Decimal(5,4),
    concentration_level String, -- low, medium, high
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(period_start)
ORDER BY (molecule_id, region_id, period_start)
SETTINGS index_granularity = 8192;

-- Таблица обновления контрактов
CREATE TABLE IF NOT EXISTS hospital_market.contract_renewals (
    id UInt64,
    lpu_id UInt32,
    lpu_name String,
    molecule_id UInt32,
    molecule_inn String,
    molecule_trade_name String,
    contract_end_date Date,
    days_until_renewal UInt32,
    contract_value Decimal(15,2),
    renewal_urgency_score Decimal(5,4),
    renewal_category String, -- critical, warning, normal
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(contract_end_date)
ORDER BY (days_until_renewal, lpu_id, molecule_id)
SETTINGS index_granularity = 8192;

-- Таблица регуляторных событий
CREATE TABLE IF NOT EXISTS hospital_market.regulatory_events (
    id UInt64,
    event_type String,
    title String,
    description String,
    source_url String,
    event_date Date,
    affected_molecule_id UInt32,
    affected_molecule_inn String,
    affected_manufacturer_id UInt32,
    affected_manufacturer_name String,
    severity String,
    impact_score Decimal(5,4),
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(event_date)
ORDER BY (event_date DESC, affected_molecule_id)
SETTINGS index_granularity = 8192;

-- Таблица сезонности
CREATE TABLE IF NOT EXISTS hospital_market.seasonality_patterns (
    id UInt64,
    molecule_id UInt32,
    molecule_inn String,
    region_id UInt32,
    region_name String,
    month UInt8,
    year UInt16,
    avg_volume Decimal(15,2),
    volume_std_dev Decimal(15,2),
    seasonality_score Decimal(5,4),
    pattern_type String, -- increasing, decreasing, stable, cyclical
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY year
ORDER BY (molecule_id, region_id, year, month)
SETTINGS index_granularity = 8192;

-- Таблица для хранения результатов дайджеста
CREATE TABLE IF NOT EXISTS hospital_market.digest_results (
    id UInt64,
    digest_date Date,
    question_id String,
    question_title String,
    result_data String, -- JSON с результатами
    result_summary String,
    execution_time_ms UInt32,
    created_at DateTime
) ENGINE = MergeTree()
PARTITION BY toYYYYMM(digest_date)
ORDER BY (digest_date DESC, question_id)
SETTINGS index_granularity = 8192;

-- Создание материализованных представлений для часто используемых запросов

-- Материализованное представление для топ возможностей
CREATE MATERIALIZED VIEW IF NOT EXISTS hospital_market.mv_top_opportunities
ENGINE = MergeTree()
PARTITION BY toYYYYMM(calculation_date)
ORDER BY (opportunity_score DESC, molecule_id)
AS SELECT
    id,
    molecule_id,
    molecule_inn,
    molecule_trade_name,
    manufacturer_id,
    manufacturer_name,
    region_id,
    region_name,
    opportunity_score,
    calculation_date,
    created_at
FROM hospital_market.opportunity_rankings
WHERE opportunity_score > 0.5;

-- Материализованное представление для топ целей продаж
CREATE MATERIALIZED VIEW IF NOT EXISTS hospital_market.mv_top_sales_targets
ENGINE = MergeTree()
PARTITION BY toYYYYMM(calculation_date)
ORDER BY (sales_outreach_score DESC, lpu_id)
AS SELECT
    id,
    lpu_id,
    lpu_name,
    molecule_id,
    molecule_inn,
    molecule_trade_name,
    awarded_volume,
    sales_outreach_score,
    hhi,
    renewal_window_days,
    calculation_date,
    created_at
FROM hospital_market.sales_outreach_rankings
WHERE sales_outreach_score > 0.6;

-- Материализованное представление для критических обновлений контрактов
CREATE MATERIALIZED VIEW IF NOT EXISTS hospital_market.mv_critical_renewals
ENGINE = MergeTree()
PARTITION BY toYYYYMM(contract_end_date)
ORDER BY (days_until_renewal, lpu_id)
AS SELECT
    id,
    lpu_id,
    lpu_name,
    molecule_id,
    molecule_inn,
    molecule_trade_name,
    contract_end_date,
    days_until_renewal,
    contract_value,
    renewal_urgency_score,
    created_at
FROM hospital_market.contract_renewals
WHERE days_until_renewal <= 90;

-- Создание индексов для оптимизации запросов

-- Индексы для tender_facts
ALTER TABLE hospital_market.tender_facts ADD INDEX idx_molecule_id molecule_id TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.tender_facts ADD INDEX idx_buyer_region_id buyer_region_id TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.tender_facts ADD INDEX idx_award_date award_date TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.tender_facts ADD INDEX idx_supplier_id supplier_id TYPE minmax GRANULARITY 8192;

-- Индексы для market_metrics
ALTER TABLE hospital_market.market_metrics ADD INDEX idx_molecule_region molecule_id, region_id TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.market_metrics ADD INDEX idx_period period_start, period_end TYPE minmax GRANULARITY 8192;

-- Индексы для opportunity_rankings
ALTER TABLE hospital_market.opportunity_rankings ADD INDEX idx_opportunity_score opportunity_score TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.opportunity_rankings ADD INDEX idx_molecule_manufacturer molecule_id, manufacturer_id TYPE minmax GRANULARITY 8192;

-- Индексы для sales_outreach_rankings
ALTER TABLE hospital_market.sales_outreach_rankings ADD INDEX idx_sales_score sales_outreach_score TYPE minmax GRANULARITY 8192;
ALTER TABLE hospital_market.sales_outreach_rankings ADD INDEX idx_lpu_molecule lpu_id, molecule_id TYPE minmax GRANULARITY 8192;
