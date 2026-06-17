-- ============================================================
-- 大数据架构综合实践 - 用户行为日志数仓分层DDL
-- 数据流: ODS(已有) → DWD → DWS → ADS
-- ============================================================

-- ============================================================
-- 1. 创建分层数据库
-- ============================================================
CREATE DATABASE IF NOT EXISTS ods
COMMENT 'Operational Data Store - 操作数据层，原始数据';
CREATE DATABASE IF NOT EXISTS dwd
COMMENT 'Data Warehouse Detail - 明细数据层，清洗解析后';
CREATE DATABASE IF NOT EXISTS dws
COMMENT 'Data Warehouse Summary - 汇总数据层，轻度聚合';
CREATE DATABASE IF NOT EXISTS ads
COMMENT 'Application Data Service - 应用数据层，面向报表';

-- ============================================================
-- 2. ODS层: 已在 userlogs.ulogs (保留不动)
--    columns: action, event_type, user_device, os, manufacturer,
--             carrier, network_type, user_region, user_ip,
--             longitude, latitude, exts, duration, ct, dt
-- ============================================================

-- ============================================================
-- 3. DWD层: 明细宽表 - 解析exts JSON字段，标准化清洗
-- ============================================================
DROP TABLE IF EXISTS dwd.dwd_user_behavior;
CREATE TABLE dwd.dwd_user_behavior (
    user_id          STRING  COMMENT '用户ID(从exts提取)',
    action           STRING  COMMENT '用户行为动作',
    event_type       STRING  COMMENT '事件类型',
    target_page      STRING  COMMENT '目标页面(JSON解析)',
    target_source    STRING  COMMENT '来源渠道(JSON解析)',
    event_target     STRING  COMMENT '事件目标(JSON解析)',
    user_device      STRING  COMMENT '设备类型: 1-iOS 2-Android',
    os               STRING  COMMENT '操作系统',
    manufacturer     STRING  COMMENT '设备厂商',
    carrier          STRING  COMMENT '运营商',
    network_type     STRING  COMMENT '网络类型: 1-WiFi 2-4G 3-3G 4-2G',
    user_region      STRING  COMMENT '用户地区编码',
    user_ip          STRING  COMMENT '用户IP',
    longitude        STRING  COMMENT '经度',
    latitude         STRING  COMMENT '纬度',
    duration         INT     COMMENT '停留时长(秒)',
    ct               BIGINT  COMMENT '客户端时间戳',
    event_time       STRING  COMMENT '事件时间(yyyy-MM-dd HH:mm:ss)'
)
COMMENT '用户行为明细宽表'
PARTITIONED BY (dt STRING COMMENT '日期分区')
STORED AS PARQUET;

-- ============================================================
-- 4. DWS层: 汇总表
-- ============================================================

-- DWS-1: 每日用户行为汇总
DROP TABLE IF EXISTS dws.dws_user_behavior_1d;
CREATE TABLE dws.dws_user_behavior_1d (
    action           STRING  COMMENT '行为类型',
    event_type       STRING  COMMENT '事件类型',
    user_cnt         BIGINT  COMMENT '用户数',
    pv               BIGINT  COMMENT '页面访问量',
    avg_duration     DOUBLE  COMMENT '平均停留时长(秒)',
    total_duration   BIGINT  COMMENT '总停留时长(秒)'
)
COMMENT '每日用户行为汇总'
PARTITIONED BY (dt STRING)
STORED AS PARQUET;

-- DWS-2: 每日地区分布汇总
DROP TABLE IF EXISTS dws.dws_user_region_1d;
CREATE TABLE dws.dws_user_region_1d (
    user_region      STRING  COMMENT '地区编码',
    region_name      STRING  COMMENT '地区名称',
    uv               BIGINT  COMMENT '独立访客数',
    pv               BIGINT  COMMENT '页面访问量',
    action_types     STRING  COMMENT '行为类型列表'
)
COMMENT '每日地区分布汇总'
PARTITIONED BY (dt STRING)
STORED AS PARQUET;

-- DWS-3: 每日设备分布汇总
DROP TABLE IF EXISTS dws.dws_user_device_1d;
CREATE TABLE dws.dws_user_device_1d (
    user_device      STRING  COMMENT '设备类型',
    os               STRING  COMMENT '操作系统',
    manufacturer     STRING  COMMENT '厂商',
    uv               BIGINT  COMMENT '独立访客数',
    pv               BIGINT  COMMENT '页面访问量',
    avg_duration     DOUBLE  COMMENT '平均时长(秒)'
)
COMMENT '每日设备分布汇总'
PARTITIONED BY (dt STRING)
STORED AS PARQUET;

-- ============================================================
-- 5. ADS层: 应用指标表
-- ============================================================

-- ADS-1: 核心指标看板
DROP TABLE IF EXISTS ads.ads_core_metrics;
CREATE TABLE ads.ads_core_metrics (
    metric_name      STRING  COMMENT '指标名称',
    metric_value     DOUBLE  COMMENT '指标值',
    metric_unit      STRING  COMMENT '单位',
    dt               STRING  COMMENT '统计日期'
)
COMMENT '核心指标看板表'
STORED AS PARQUET;

-- ADS-2: Top行为分布
DROP TABLE IF EXISTS ads.ads_top_actions;
CREATE TABLE ads.ads_top_actions (
    action           STRING  COMMENT '行为类型',
    pv               BIGINT  COMMENT '次数',
    uv               BIGINT  COMMENT '用户数',
    proportion       DOUBLE  COMMENT '占比(%)',
    dt               STRING  COMMENT '统计日期'
)
COMMENT 'Top行为分布表'
STORED AS PARQUET;

-- ADS-3: 地区热力图数据
DROP TABLE IF EXISTS ads.ads_region_heatmap;
CREATE TABLE ads.ads_region_heatmap (
    user_region      STRING  COMMENT '地区编码',
    pv               BIGINT  COMMENT '访问量',
    uv               BIGINT  COMMENT '用户数',
    longitude        STRING  COMMENT '经度',
    latitude         STRING  COMMENT '纬度',
    dt               STRING  COMMENT '统计日期'
)
COMMENT '地区热力图数据'
STORED AS PARQUET;

-- === 数仓分层DDL执行完成 ===
