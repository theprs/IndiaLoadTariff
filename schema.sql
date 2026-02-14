-- Create the energy_data table
CREATE TABLE IF NOT EXISTS energy_data (
    timestamp TIMESTAMPTZ NOT NULL,
    region TEXT NOT NULL,
    load_mw DOUBLE PRECISION,
    temperature DOUBLE PRECISION,
    humidity DOUBLE PRECISION,
    wind_speed DOUBLE PRECISION,
    precipitation DOUBLE PRECISION,
    UNIQUE (timestamp, region)
);

-- Convert to TimescaleDB hypertable
-- partitioned by timestamp (default 7 days chunks usually, passing only 'timestamp' uses defaults)
SELECT create_hypertable('energy_data', 'timestamp', if_not_exists => TRUE);

-- Indexes for common query patterns
CREATE INDEX IF NOT EXISTS idx_energy_data_region_time ON energy_data (region, timestamp DESC);

-- Optional: Enable compression to save space (TimescaleDB feature)
-- SEGMENT BY region ensures data for same region is compressed together
ALTER TABLE energy_data SET (
    timescaledb.compress,
    timescaledb.compress_segmentby = 'region'
);

-- Add compression policy (compress data older than 2 weeks)
SELECT add_compression_policy('energy_data', INTERVAL '2 weeks', if_not_exists => TRUE);
