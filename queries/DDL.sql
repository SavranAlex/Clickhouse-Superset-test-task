create database if not exists data_marts on cluster dev_cluster;

CREATE TABLE IF NOT EXISTS data_marts.messages_mart_local ON CLUSTER dev_cluster
(
    customer_id UInt32,
    application_uuid UUID,
    message_id UUID,
    sent_date DateTime64(6),
    sender LowCardinality(String) DEFAULT 'not_defined',
    receiver UInt64,
    country LowCardinality(String) DEFAULT 'not_defined',
    segment_count UInt32,
    delivery_status LowCardinality(String) DEFAULT 'UNKNOWN',
    attempt_number UInt8,
    delivery_time UInt16,
    price Float32,
    currency LowCardinality(String),
    receiver_operator LowCardinality(String) DEFAULT 'not_defined',
    direction UInt8,

    INDEX idx_operator receiver_operator TYPE set(20) GRANULARITY 4,
    INDEX idx_status delivery_status TYPE set(10) GRANULARITY 4
)
ENGINE = ReplicatedMergeTree('/clickhouse/tables/{shard}/messages_mart_local', '{replica}')
PARTITION BY toYYYYMM(sent_date)
ORDER BY (sender, country, toStartOfDay(sent_date), customer_id);

CREATE TABLE IF NOT EXISTS data_marts.messages_mart ON CLUSTER dev_cluster
AS data_marts.messages_mart_local
ENGINE = Distributed('dev_cluster', 'data_marts', 'messages_mart_local', customer_id);