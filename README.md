# 大数据平台 — 全链路数据治理系统

从零搭建 **3 节点 Hadoop 分布式集群**，集成 **8 个核心大数据组件**，实现用户行为日志从采集、存储、数仓加工、调度到 BI 可视化的**全链路自动化**。配套自研 Swiss Style 监控大屏。

## 核心成果

- **完整数据链路**：OpenResty 采集 → Flume → HDFS → Hive 数仓 → DolphinScheduler 调度 → SuperSet 可视化，端到端打通
- **规范数仓分层**：严格按 ODS / DWD / DWS / ADS 四层建模，PARQUET 列式存储 + 分区表
- **自研监控大屏**：`dashboard.html` 单文件集成 6 项 KPI 指标卡、数据流粒子动画、33 张运行截图

## 技术架构

```
OpenResty(日志生成) → Flume(采集) → HDFS(存储) → Hive(数仓加工) → DolphinScheduler(调度) → SuperSet(可视化)
```

## 组件清单

| 组件 | 版本 | 端口 |
|------|------|------|
| Hadoop | 3.1.3 | 9870 (NN), 8088 (RM) |
| ZooKeeper | 3.6.1 | 2181 |
| Flume | 1.9.0 | - |
| Hive | 2.3.9 | 10000 (HS2) |
| Zeppelin | 0.10.1 | 28080 |
| DolphinScheduler | 2.0.5 | 12345 |
| SuperSet | 2.1.1 | 8088 |
| OpenResty | - | 80 |

## 数仓分层设计

```
ODS（操作层）→ DWD（明细层）→ DWS（汇总层）→ ADS（应用层）
原始 JSON      解析+清洗+编码映射   三维度日粒度汇总     BI 指标宽表
```

- ODS：JsonSerDe 解析，按 dt 分区
- DWD：PARQUET 列式存储，5 类编码映射
- DWS：按行为/区域/设备三维度汇总
- ADS：核心 KPI / Top Actions / 区域热力图

## 集群部署

| 节点 | 角色 |
|------|------|
| bigdatam10 | NameNode + ResourceManager + Hive MetaStore/HS2 + SuperSet + Zeppelin + DS Master + ZK |
| bigdatas20 | DataNode + NodeManager + DS Worker + ZK |
| bigdatas30 | DataNode + NodeManager + SecondaryNameNode + DS Worker + ZK |

## 监控仪表盘

`dashboard.html`（Swiss Style 设计，ECharts 渲染）：
- 6 项核心 KPI 指标卡
- 数据流粒子动画
- 实时日志终端
- 33 张运行截图灯箱
- SQL 代码高亮

## 目录结构

```
03_源代码/
├── hadoop/      # core-site.xml, hdfs-site.xml 等
├── hive/        # hive-site.xml + 3 个 SQL 脚本
├── flume/       # Flume Agent 配置
├── dolphinscheduler/  # 数据源 + 部署脚本
├── superset/    # Python 配置 + 部署脚本
├── zeppelin/    # 解释器配置
├── zookeeper/   # zoo.cfg
├── openresty/   # nginx.conf
└── 系统bin目录/  # myhadoop.sh, zk.sh
```
