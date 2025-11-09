-- =====================================================
-- 🌐 TRANSIT TERMINAL SYSTEM DATABASE SCHEMA
-- Unified schema for Exporter → FF → NVOCC → VOCC + Blockchain Sync
-- Compatible with all *_sync.py and forecast scripts
-- =====================================================

-- =============================
-- 📦 DEPOTS
-- =============================
CREATE TABLE IF NOT EXISTS depots (
    id SERIAL PRIMARY KEY,
    onchain_id BIGINT,
    code TEXT UNIQUE NOT NULL,
    container_type TEXT,
    available_teu INTEGER,
    storage_cost_per_teu INTEGER,
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- ⚓ PORTS
-- =============================
CREATE TABLE IF NOT EXISTS ports (
    id SERIAL PRIMARY KEY,
    onchain_id BIGINT,
    name TEXT UNIQUE NOT NULL,
    country TEXT,
    slot_capacity_teu INTEGER,
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 🗺️ DISTANCE MATRIX
-- =============================
CREATE TABLE IF NOT EXISTS distance_matrix (
    id SERIAL PRIMARY KEY,
    depot_code TEXT REFERENCES depots(code) ON DELETE CASCADE,
    port_name TEXT REFERENCES ports(name) ON DELETE CASCADE,
    distance_km FLOAT,
    reposition_cost_per_teu FLOAT,
    UNIQUE (depot_code, port_name)
);

-- =============================
-- 💲 COST PARAMETERS
-- =============================
CREATE TABLE IF NOT EXISTS cost_parameters (
    id SERIAL PRIMARY KEY,
    booking_cost FLOAT,
    shortage_cost FLOAT,
    idle_cost FLOAT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 🚚 CONTAINERS
-- =============================
CREATE TABLE IF NOT EXISTS containers (
    id SERIAL PRIMARY KEY,
    onchain_id BIGINT,
    external_ref TEXT UNIQUE,
    container_type TEXT,
    current_depot TEXT REFERENCES depots(code),
    current_port TEXT REFERENCES ports(name),
    owner_address TEXT,
    status TEXT DEFAULT 'Idle',       -- e.g. Idle, In Transit, Loaded
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 🔗 BLOCKCHAIN TRANSACTIONS
-- =============================
CREATE TABLE IF NOT EXISTS blockchain_txns (
    id SERIAL PRIMARY KEY,
    event_type TEXT,
    tx_hash TEXT,
    actor_address TEXT,
    payload_hash TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 🏭 EXPORTER DATA
-- =============================
CREATE TABLE IF NOT EXISTS exporter_weekly_data (
    id SERIAL PRIMARY KEY,
    week_start DATE,
    production_volume BIGINT,
    po_quantity BIGINT,
    packing_factor DOUBLE PRECISION,
    sku_mix_index DOUBLE PRECISION,
    cbm_per_unit DOUBLE PRECISION,
    weight_per_unit DOUBLE PRECISION,
    cartons_per_pallet INT,
    pallets_per_teu INT,
    lead_time_days DOUBLE PRECISION,
    factory_uptime_pct DOUBLE PRECISION,
    backlog_units BIGINT,
    freight_rate_index DOUBLE PRECISION,
    teu_actual DOUBLE PRECISION
);

CREATE TABLE IF NOT EXISTS exporter_data_hash (
    id SERIAL PRIMARY KEY,
    dataset_hash TEXT UNIQUE,
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- ⚙️ PREPROCESSING + FORECASTING
-- =============================
CREATE TABLE IF NOT EXISTS preprocessing_metadata (
    id SERIAL PRIMARY KEY,
    preprocessing_hash TEXT UNIQUE NOT NULL,
    input_dataset_hash TEXT REFERENCES exporter_data_hash(dataset_hash),
    seq_len INT,
    horizon INT,
    feature_count INT,
    scaler_dir TEXT,
    train_samples INT,
    val_samples INT,
    test_samples INT,
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE IF NOT EXISTS forecast_metadata (
    id SERIAL PRIMARY KEY,
    forecast_hash TEXT NOT NULL,
    preprocessing_hash TEXT REFERENCES preprocessing_metadata(preprocessing_hash),
    model_path TEXT,
    best_config JSONB,
    mape DOUBLE PRECISION,
    rmse DOUBLE PRECISION,
    mae DOUBLE PRECISION,
    coverage DOUBLE PRECISION,
    mean_interval_width DOUBLE PRECISION,
    mape_booking DOUBLE PRECISION,
    rmse_booking DOUBLE PRECISION,
    onchain_tx TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 📦 BOOKING PROPOSALS (Freight Forwarder)
-- =============================
CREATE TABLE IF NOT EXISTS booking_proposals (
    id SERIAL PRIMARY KEY,
    proposal_id TEXT UNIQUE,
    period TEXT,
    p10 DOUBLE PRECISION,
    p50 DOUBLE PRECISION,
    p90 DOUBLE PRECISION,
    alpha DOUBLE PRECISION,
    booking_teu DOUBLE PRECISION,
    earliest_ready DATE,
    latest_ship DATE,
    confidence_score DOUBLE PRECISION,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now(),
    onchain_tx TEXT
);

-- =============================
-- 🚢 NVOCC OPTIMIZATION RESULTS
-- =============================
CREATE TABLE IF NOT EXISTS nvocc_results (
    id SERIAL PRIMARY KEY,
    plan_id TEXT UNIQUE NOT NULL,             -- unique plan run ID (e.g. PLAN-1730889000)
    plan_hash TEXT NOT NULL,                  -- SHA256 hash of combined plan JSON
    total_reposition_cost DOUBLE PRECISION,
    booking_cost DOUBLE PRECISION,
    shortage_cost DOUBLE PRECISION,
    idle_cost DOUBLE PRECISION,
    total_cost DOUBLE PRECISION,
    plan_json JSONB,                          -- full allocations, bookings, idle, cost breakdown
    onchain_tx TEXT,                          -- hash of AllocationRegistry publish tx
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

CREATE TABLE IF NOT EXISTS nvocc_allocation_plan (
    id SERIAL PRIMARY KEY,
    plan_id TEXT REFERENCES nvocc_results(plan_id) ON DELETE CASCADE,
    depot_id TEXT REFERENCES depots(code),
    port_id TEXT REFERENCES ports(name),
    allocated_teu DOUBLE PRECISION NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);

-- =============================
-- 🧾 NVOCC DATA HASH HISTORY
-- =============================
CREATE TABLE IF NOT EXISTS nvocc_data_hash (
    id SERIAL PRIMARY KEY,
    data_hash TEXT,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);
-- =====================================================
-- 🚛 CONTAINER MOVEMENT HISTORY (NVOCC ↔ VOCC Operations)
-- =====================================================
CREATE TABLE IF NOT EXISTS container_movements (
    id SERIAL PRIMARY KEY,
    container_id INTEGER REFERENCES containers(id) ON DELETE CASCADE,
    plan_id TEXT REFERENCES nvocc_results(plan_id) ON DELETE SET NULL,
    from_depot TEXT REFERENCES depots(code) ON DELETE SET NULL,
    to_port TEXT REFERENCES ports(name) ON DELETE SET NULL,
    moved_teu DOUBLE PRECISION DEFAULT 1,      -- typically 1 TEU per container
    movement_type TEXT DEFAULT 'DepotToPort',  -- e.g. DepotToPort, PortToDepot, DepotToDepot
    onchain_tx TEXT,                           -- blockchain transaction hash if published
    created_at TIMESTAMP WITH TIME ZONE DEFAULT now()
);