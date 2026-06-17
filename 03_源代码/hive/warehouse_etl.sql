-- ============================================================
-- 大数据架构综合实践 - 用户行为日志 ETL 脚本
-- 数据流: ODS → DWD → DWS → ADS
-- ============================================================

-- ============================================================
-- Step 1: ODS → DWD (数据清洗+JSON解析)
-- ============================================================
-- 设置动态分区
SET hive.exec.dynamic.partition=true;
SET hive.exec.dynamic.partition.mode=nonstrict;

INSERT OVERWRITE TABLE dwd.dwd_user_behavior PARTITION(dt)
SELECT
    -- 从exts JSON提取user_id
    COALESCE(get_json_object(exts, '$.event_target'), 'unknown') AS user_id,
    action,
    event_type,
    COALESCE(get_json_object(exts, '$.target_page'), 'unknown')  AS target_page,
    COALESCE(get_json_object(exts, '$.target_source'), 'unknown') AS target_source,
    COALESCE(get_json_object(exts, '$.event_target'), 'unknown') AS event_target,
    CASE WHEN user_device = '1' THEN 'iOS'
         WHEN user_device = '2' THEN 'Android'
         WHEN user_device IS NULL OR user_device = 'NULL' THEN 'Web'
         ELSE user_device END AS user_device,
    CASE WHEN os IS NULL OR os = 'NULL' THEN 'Unknown'
         ELSE os END AS os,
    CASE WHEN manufacturer IS NULL OR manufacturer = 'NULL' THEN 'Unknown'
         ELSE manufacturer END AS manufacturer,
    CASE WHEN carrier = '1' THEN '中国移动'
         WHEN carrier = '2' THEN '中国联通'
         WHEN carrier = '3' THEN '中国电信'
         WHEN carrier IS NULL OR carrier = 'NULL' THEN 'Unknown'
         ELSE carrier END AS carrier,
    CASE WHEN network_type = '1' THEN 'WiFi'
         WHEN network_type = '2' THEN '4G'
         WHEN network_type = '3' THEN '3G'
         WHEN network_type = '4' THEN '2G'
         WHEN network_type IS NULL OR network_type = 'NULL' THEN 'Unknown'
         ELSE network_type END AS network_type,
    user_region,
    user_ip,
    longitude,
    latitude,
    COALESCE(duration, 0) AS duration,
    ct,
    FROM_UNIXTIME(CAST(ct/1000 AS BIGINT), 'yyyy-MM-dd HH:mm:ss') AS event_time,
    dt
FROM userlogs.ulogs
WHERE dt IS NOT NULL;

-- ============================================================
-- Step 2: DWD → DWS (每日汇总)
-- ============================================================

-- DWS-1: 每日用户行为汇总
INSERT OVERWRITE TABLE dws.dws_user_behavior_1d PARTITION(dt)
SELECT
    action,
    event_type,
    COUNT(DISTINCT user_id)  AS user_cnt,
    COUNT(1)                  AS pv,
    ROUND(AVG(duration), 2)   AS avg_duration,
    SUM(duration)             AS total_duration,
    dt
FROM dwd.dwd_user_behavior
GROUP BY action, event_type, dt;

-- DWS-2: 每日地区分布汇总
INSERT OVERWRITE TABLE dws.dws_user_region_1d PARTITION(dt)
SELECT
    user_region,
    CONCAT('region_', user_region) AS region_name,
    COUNT(DISTINCT user_id)  AS uv,
    COUNT(1)                  AS pv,
    CONCAT_WS(',', COLLECT_SET(action)) AS action_types,
    dt
FROM dwd.dwd_user_behavior
WHERE user_region IS NOT NULL AND user_region != 'NULL'
GROUP BY user_region, dt;

-- DWS-3: 每日设备分布汇总
INSERT OVERWRITE TABLE dws.dws_user_device_1d PARTITION(dt)
SELECT
    user_device,
    os,
    manufacturer,
    COUNT(DISTINCT user_id)  AS uv,
    COUNT(1)                  AS pv,
    ROUND(AVG(duration), 2)   AS avg_duration,
    dt
FROM dwd.dwd_user_behavior
GROUP BY user_device, os, manufacturer, dt;

-- ============================================================
-- Step 3: DWS → ADS (应用指标)
-- ============================================================

-- ADS-1: 核心指标看板
INSERT OVERWRITE TABLE ads.ads_core_metrics
SELECT 'total_pv'       AS metric_name, CAST(COUNT(1) AS DOUBLE) AS metric_value, '次'       AS metric_unit, MAX(dt) AS dt FROM dwd.dwd_user_behavior
UNION ALL
SELECT 'total_uv'       AS metric_name, CAST(COUNT(DISTINCT user_id) AS DOUBLE), '人', MAX(dt) FROM dwd.dwd_user_behavior
UNION ALL
SELECT 'avg_duration'   AS metric_name, ROUND(AVG(duration), 2), '秒', MAX(dt) FROM dwd.dwd_user_behavior
UNION ALL
SELECT 'action_types'   AS metric_name, CAST(COUNT(DISTINCT action) AS DOUBLE), '种', MAX(dt) FROM dwd.dwd_user_behavior
UNION ALL
SELECT 'region_count'   AS metric_name, CAST(COUNT(DISTINCT user_region) AS DOUBLE), '个', MAX(dt) FROM dwd.dwd_user_behavior;

-- ADS-2: Top行为分布
INSERT OVERWRITE TABLE ads.ads_top_actions
SELECT
    action,
    COUNT(1)                  AS pv,
    COUNT(DISTINCT user_id)   AS uv,
    ROUND(COUNT(1) * 100.0 / SUM(COUNT(1)) OVER(), 1) AS proportion,
    MAX(dt)                   AS dt
FROM dwd.dwd_user_behavior
GROUP BY action;

-- ADS-3: 地区热力图数据
INSERT OVERWRITE TABLE ads.ads_region_heatmap
SELECT
    user_region,
    COUNT(1)                  AS pv,
    COUNT(DISTINCT user_id)   AS uv,
    MAX(longitude)            AS longitude,
    MAX(latitude)             AS latitude,
    MAX(dt)                   AS dt
FROM dwd.dwd_user_behavior
WHERE user_region IS NOT NULL AND user_region != 'NULL'
GROUP BY user_region;

-- === ETL 执行完成 ===
