# 实验十：大数据组件任务调度工具DolphinScheduler的部署和使用

## 实验目的
1. 掌握DolphinScheduler的安装部署方法
2. 掌握DolphinScheduler的调度流程配置
3. 掌握DolphinScheduler的任务执行流程配置
4. 掌握DolphinScheduler的任务链配置（ODS→DWD→ADS）

## 实验环境
- 集群节点：bigdatam10（Master），bigdatas20（Slave），bigdatas30（Slave）
- 操作系统：CentOS 7
- Java版本：JDK 1.8
- MySQL版本：5.7

## 文件说明

### 脚本文件
| 文件名 | 说明 | 执行节点 |
|--------|------|----------|
| `01_环境准备.sh` | 安装依赖、创建用户、配置SSH免密 | 所有节点 |
| `02_数据库初始化.sh` | 创建数据库、初始化表结构 | Master节点 |
| `03_配置文件修改.sh` | 修改DolphinScheduler配置文件 | Master节点 |
| `04_集群部署.sh` | 部署Master、Worker、API、Alert服务 | Master节点 |

### 文档文件
| 文件名 | 说明 |
|--------|------|
| `05_调度流程配置.md` | 项目创建、工作流定义、定时调度配置 |
| `06_任务执行流程配置.md` | Shell节点、参数传递、时间自定义参数配置 |
| `07_任务链配置.md` | ODS→DWD→ADS依赖链路配置 |

## 执行步骤

### 步骤1：环境准备
```bash
# 在所有节点执行
bash 01_环境准备.sh
```

### 步骤2：数据库初始化
```bash
# 在Master节点执行
bash 02_数据库初始化.sh
```

### 步骤3：配置文件修改
```bash
# 在Master节点执行
bash 03_配置文件修改.sh
```

### 步骤4：集群部署
```bash
# 在Master节点执行
bash 04_集群部署.sh
```

### 步骤5：配置调度流程
按照 `05_调度流程配置.md` 中的步骤在Web UI中配置

### 步骤6：配置任务执行流程
按照 `06_任务执行流程配置.md` 中的步骤在Web UI中配置

### 步骤7：配置任务链
按照 `07_任务链配置.md` 中的步骤在Web UI中配置

## Web UI访问
- 地址：http://bigdatam10:12345/dolphinscheduler
- 用户名：admin
- 密码：dolphinscheduler123

## 注意事项
1. 所有脚本需要使用 `dolphinscheduler` 用户执行
2. 确保MySQL服务已启动
3. 确保Hadoop集群已启动
4. 确保Zookeeper集群已启动
5. 确保防火墙已关闭或开放相应端口

## 常见问题
1. **数据库连接失败**：检查MySQL服务状态和用户权限
2. **SSH免密失败**：检查SSH配置和用户权限
3. **服务启动失败**：检查日志文件和端口占用
4. **Web UI无法访问**：检查防火墙和端口配置
