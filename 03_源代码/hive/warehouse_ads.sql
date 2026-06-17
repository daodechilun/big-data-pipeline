-- ============================================================
-- ADS层 - 单独INSERT，逐条执行避免UNION ALL爆炸
-- ============================================================

-- ADS-1: 核心指标（总PV）
INSERT OVERWRITE TABLE ads.ads_core_metrics
SELECT 'total_pv', CAST(COUNT(1) AS DOUBLE), '次', MAX(dt)
FROM dwd.dwd_user_behavior;

-- 核心指标（总UV）
INSERT INTO ads.ads_core_metrics
SELECT 'total_uv', CAST(COUNT(DISTINCT user_id) AS DOUBLE), '人', MAX(dt)
FROM dwd.dwd_user_behavior;

-- 核心指标（平均时长）
INSERT INTO ads.ads_core_metrics
SELECT 'avg_duration', ROUND(AVG(duration), 2), '秒', MAX(dt)
FROM dwd.dwd_user_behavior;

-- 核心指标（行为类型数）
INSERT INTO ads.ads_core_metrics
SELECT 'action_types', CAST(COUNT(DISTINCT action) AS DOUBLE), '种', MAX(dt)
FROM dwd.dwd_user_behavior;

-- ADS-2: Top行为分布
INSERT OVERWRITE TABLE ads.ads_top_actions
SELECT action, COUNT(1), COUNT(DISTINCT user_id),
       ROUND(COUNT(1)*100.0/(SELECT COUNT(1) FROM dwd.dwd_user_behavior), 1),
       MAX(dt)
FROM dwd.dwd_user_behavior
GROUP BY action;

-- ADS-3: 地区热力图
INSERT OVERWRITE TABLE ads.ads_region_heatmap
SELECT user_region, COUNT(1), COUNT(DISTINCT user_id),
       MAX(longitude), MAX(latitude), MAX(dt)
FROM dwd.dwd_user_behavior
WHERE user_region IS NOT NULL AND user_region != 'NULL'
GROUP BY user_region;
