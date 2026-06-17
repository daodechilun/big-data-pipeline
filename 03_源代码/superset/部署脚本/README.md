# 实验十一：大数据BI可视化组件SuperSet部署及使用

## 实验目的
1. 掌握SuperSet的安装部署方法
2. 掌握SuperSet的数据源配置
3. 掌握SuperSet的常用操作（数据集、SQL查询、图表）

## 实验环境
- 集群节点：bigdatam10（Master）
- 操作系统：CentOS 7
- Python版本：3.8
- MySQL版本：5.7

## 文件说明

### 脚本文件
| 文件名 | 说明 | 执行节点 |
|--------|------|----------|
| `01_Python环境准备.sh` | 安装Python3.8、创建虚拟环境 | Master节点 |
| `02_SuperSet安装.sh` | 安装SuperSet及其依赖 | Master节点 |
| `03_数据库初始化.sh` | 创建数据库、初始化表结构、创建管理员 | Master节点 |
| `04_SuperSet启动.sh` | 启动SuperSet服务 | Master节点 |

### 文档文件
| 文件名 | 说明 |
|--------|------|
| `05_数据源配置.md` | MySQL和Hive数据源配置、数据集创建、SQL查询、图表创建 |
| `06_常用操作指南.md` | 数据集管理、SQL查询、图表操作、仪表板操作 |

## 执行步骤

### 步骤1：Python环境准备
```bash
# 在Master节点执行
bash 01_Python环境准备.sh
```

### 步骤2：SuperSet安装
```bash
# 在Master节点执行
bash 02_SuperSet安装.sh
```

### 步骤3：数据库初始化
```bash
# 在Master节点执行
bash 03_数据库初始化.sh
```

### 步骤4：SuperSet启动
```bash
# 在Master节点执行
bash 04_SuperSet启动.sh
```

### 步骤5：配置数据源
按照 `05_数据源配置.md` 中的步骤在Web UI中配置

### 步骤6：常用操作
按照 `06_常用操作指南.md` 中的步骤进行操作

## Web UI访问
- 地址：http://bigdatam10:8088
- 用户名：admin
- 密码：admin123

## 注意事项
1. 所有脚本需要使用root用户执行
2. 确保MySQL服务已启动
3. 确保Python3.8已正确安装
4. 确保虚拟环境已激活
5. 确保防火墙已关闭或开放8088端口

## 常见问题
1. **Python安装失败**：检查依赖包是否安装完整
2. **SuperSet安装失败**：检查网络连接和pip源
3. **数据库连接失败**：检查MySQL服务状态和用户权限
4. **Web UI无法访问**：检查防火墙和端口配置
5. **数据源连接失败**：检查数据库服务和连接配置
