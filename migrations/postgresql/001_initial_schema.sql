-- Начальная схема PostgreSQL для Hospital Market Intelligence Platform
-- Создание таблиц для метаданных и конфигурации

-- Создание схемы
CREATE SCHEMA IF NOT EXISTS hospital_market;

-- Таблица ресурсов (источников данных)
CREATE TABLE IF NOT EXISTS hospital_market.resources (
    id SERIAL PRIMARY KEY,
    resource_id VARCHAR(50) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    base_url VARCHAR(500) NOT NULL,
    adapter_name VARCHAR(100) NOT NULL,
    robots_policy TEXT,
    rate_limit_requests_per_minute INTEGER DEFAULT 60,
    rate_limit_delay_between_requests INTEGER DEFAULT 1000,
    enabled BOOLEAN DEFAULT true,
    priority INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблица для хранения raw данных
CREATE TABLE IF NOT EXISTS hospital_market.raw_snapshots (
    id SERIAL PRIMARY KEY,
    resource_id VARCHAR(50) NOT NULL,
    url VARCHAR(1000) NOT NULL,
    html_content TEXT,
    structured_data JSONB,
    content_hash VARCHAR(64) UNIQUE NOT NULL,
    retrieved_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    processing_status VARCHAR(20) DEFAULT 'pending',
    error_message TEXT,
    FOREIGN KEY (resource_id) REFERENCES hospital_market.resources(resource_id)
);

-- Таблица молекул
CREATE TABLE IF NOT EXISTS hospital_market.molecules (
    id SERIAL PRIMARY KEY,
    inn VARCHAR(20) UNIQUE NOT NULL,
    trade_name VARCHAR(255),
    atc_codes TEXT[], -- Массив ATC кодов
    synonyms JSONB, -- JSON с синонимами
    is_generic BOOLEAN DEFAULT false,
    registration_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблица производителей
CREATE TABLE IF NOT EXISTS hospital_market.manufacturers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    country VARCHAR(100),
    ogrn VARCHAR(15),
    inn VARCHAR(12),
    normalized_aliases JSONB, -- JSON с нормализованными названиями
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблица регионов
CREATE TABLE IF NOT EXISTS hospital_market.regions (
    id SERIAL PRIMARY KEY,
    okato_code VARCHAR(11) UNIQUE,
    iso_code VARCHAR(10),
    name VARCHAR(255) NOT NULL,
    federal_district VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблица медицинских учреждений (ЛПУ)
CREATE TABLE IF NOT EXISTS hospital_market.healthcare_facilities (
    id SERIAL PRIMARY KEY,
    name VARCHAR(500) NOT NULL,
    ogrn VARCHAR(15),
    inn VARCHAR(12),
    region_id INTEGER,
    address TEXT,
    facility_type VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (region_id) REFERENCES hospital_market.regions(id)
);

-- Таблица тендеров/закупок
CREATE TABLE IF NOT EXISTS hospital_market.tenders (
    id SERIAL PRIMARY KEY,
    source_system VARCHAR(50) NOT NULL,
    tender_id VARCHAR(100) NOT NULL,
    lot_id VARCHAR(100),
    buyer_id INTEGER, -- Ссылка на ЛПУ или региональный орган
    item_text TEXT,
    molecule_id INTEGER,
    atc_code VARCHAR(10),
    quantity DECIMAL(15,2),
    unit VARCHAR(50),
    unit_price DECIMAL(15,2),
    total_value DECIMAL(15,2),
    supplier_id INTEGER, -- Ссылка на производителя/дистрибьютора
    award_date DATE,
    status VARCHAR(50),
    contract_start_date DATE,
    contract_end_date DATE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (buyer_id) REFERENCES hospital_market.healthcare_facilities(id),
    FOREIGN KEY (molecule_id) REFERENCES hospital_market.molecules(id),
    FOREIGN KEY (supplier_id) REFERENCES hospital_market.manufacturers(id)
);

-- Таблица событий (регуляторные изменения, санкции и т.д.)
CREATE TABLE IF NOT EXISTS hospital_market.events (
    id SERIAL PRIMARY KEY,
    event_type VARCHAR(50) NOT NULL,
    title VARCHAR(500) NOT NULL,
    description TEXT,
    source_url VARCHAR(1000),
    event_date DATE,
    affected_molecule_id INTEGER,
    affected_manufacturer_id INTEGER,
    severity VARCHAR(20) DEFAULT 'medium',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (affected_molecule_id) REFERENCES hospital_market.molecules(id),
    FOREIGN KEY (affected_manufacturer_id) REFERENCES hospital_market.manufacturers(id)
);

-- Таблица конфигурации вопросов для дайджеста
CREATE TABLE IF NOT EXISTS hospital_market.digest_questions (
    id SERIAL PRIMARY KEY,
    question_id VARCHAR(50) UNIQUE NOT NULL,
    title VARCHAR(255) NOT NULL,
    description TEXT,
    query_template TEXT NOT NULL,
    output_type VARCHAR(20) DEFAULT 'table',
    columns JSONB, -- JSON с названиями колонок
    enabled BOOLEAN DEFAULT true,
    priority INTEGER DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Таблица для хранения дайджестов
CREATE TABLE IF NOT EXISTS hospital_market.digests (
    id SERIAL PRIMARY KEY,
    digest_date DATE NOT NULL,
    title VARCHAR(255) NOT NULL,
    content TEXT NOT NULL,
    format VARCHAR(20) DEFAULT 'markdown',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(digest_date)
);

-- Индексы для оптимизации запросов
CREATE INDEX IF NOT EXISTS idx_raw_snapshots_resource_id ON hospital_market.raw_snapshots(resource_id);
CREATE INDEX IF NOT EXISTS idx_raw_snapshots_retrieved_at ON hospital_market.raw_snapshots(retrieved_at);
CREATE INDEX IF NOT EXISTS idx_raw_snapshots_content_hash ON hospital_market.raw_snapshots(content_hash);
CREATE INDEX IF NOT EXISTS idx_raw_snapshots_processing_status ON hospital_market.raw_snapshots(processing_status);

CREATE INDEX IF NOT EXISTS idx_molecules_inn ON hospital_market.molecules(inn);
CREATE INDEX IF NOT EXISTS idx_molecules_atc_codes ON hospital_market.molecules USING GIN(atc_codes);
CREATE INDEX IF NOT EXISTS idx_molecules_is_generic ON hospital_market.molecules(is_generic);

CREATE INDEX IF NOT EXISTS idx_manufacturers_name ON hospital_market.manufacturers(name);
CREATE INDEX IF NOT EXISTS idx_manufacturers_ogrn ON hospital_market.manufacturers(ogrn);
CREATE INDEX IF NOT EXISTS idx_manufacturers_inn ON hospital_market.manufacturers(inn);

CREATE INDEX IF NOT EXISTS idx_regions_okato_code ON hospital_market.regions(okato_code);
CREATE INDEX IF NOT EXISTS idx_regions_name ON hospital_market.regions(name);

CREATE INDEX IF NOT EXISTS idx_healthcare_facilities_name ON hospital_market.healthcare_facilities(name);
CREATE INDEX IF NOT EXISTS idx_healthcare_facilities_region_id ON hospital_market.healthcare_facilities(region_id);
CREATE INDEX IF NOT EXISTS idx_healthcare_facilities_ogrn ON hospital_market.healthcare_facilities(ogrn);

CREATE INDEX IF NOT EXISTS idx_tenders_source_system ON hospital_market.tenders(source_system);
CREATE INDEX IF NOT EXISTS idx_tenders_tender_id ON hospital_market.tenders(tender_id);
CREATE INDEX IF NOT EXISTS idx_tenders_buyer_id ON hospital_market.tenders(buyer_id);
CREATE INDEX IF NOT EXISTS idx_tenders_molecule_id ON hospital_market.tenders(molecule_id);
CREATE INDEX IF NOT EXISTS idx_tenders_award_date ON hospital_market.tenders(award_date);
CREATE INDEX IF NOT EXISTS idx_tenders_contract_end_date ON hospital_market.tenders(contract_end_date);

CREATE INDEX IF NOT EXISTS idx_events_event_type ON hospital_market.events(event_type);
CREATE INDEX IF NOT EXISTS idx_events_event_date ON hospital_market.events(event_date);
CREATE INDEX IF NOT EXISTS idx_events_affected_molecule_id ON hospital_market.events(affected_molecule_id);

CREATE INDEX IF NOT EXISTS idx_digest_questions_question_id ON hospital_market.digest_questions(question_id);
CREATE INDEX IF NOT EXISTS idx_digest_questions_enabled ON hospital_market.digest_questions(enabled);

CREATE INDEX IF NOT EXISTS idx_digests_digest_date ON hospital_market.digests(digest_date);

-- Триггер для автоматического обновления updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Применение триггера к таблицам
CREATE TRIGGER update_resources_updated_at BEFORE UPDATE ON hospital_market.resources FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_molecules_updated_at BEFORE UPDATE ON hospital_market.molecules FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_manufacturers_updated_at BEFORE UPDATE ON hospital_market.manufacturers FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_regions_updated_at BEFORE UPDATE ON hospital_market.regions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_healthcare_facilities_updated_at BEFORE UPDATE ON hospital_market.healthcare_facilities FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_tenders_updated_at BEFORE UPDATE ON hospital_market.tenders FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_digest_questions_updated_at BEFORE UPDATE ON hospital_market.digest_questions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
