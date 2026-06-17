#!/bin/bash
# =============================================================================
# 实验十：DolphinScheduler部署 - 配置文件修改脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "DolphinScheduler 配置文件修改"
echo "=========================================="

DS_HOME=/opt/module/dolphinscheduler/dolphinscheduler-bin

# 1. 修改install_env.sh
echo "[1/4] 修改install_env.sh..."
cat > $DS_HOME/bin/env/install_env.sh << 'EOF'
# 安装目录
ips=${ips:-"bigdatam10 bigdatas20 bigdatas30"}
masters=${masters:-"bigdatam10"}
workers=${workers:-"bigdatas20:default,bigdatas30:default"}
alertServer=${alertServer:-"bigdatam10"}
apiServers=${apiServers:-"bigdatam10"}
installPath=${installPath:-"/opt/module/dolphinscheduler/dolphinscheduler"}
deployUser=${deployUser:-"dolphinscheduler"}
zkRoot=${zkRoot:-"/dolphinscheduler"}
EOF

# 2. 修改dolphinscheduler_env.sh
echo "[2/4] 修改dolphinscheduler_env.sh..."
cat > $DS_HOME/bin/env/dolphinscheduler_env.sh << 'EOF'
# Java环境
export JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk

# 数据库配置
export DATABASE=mysql
export SPRING_PROFILES_ACTIVE=${DATABASE}
export SPRING_DATASOURCE_URL="jdbc:mysql://bigdatam10:3306/dolphinscheduler?useUnicode=true&characterEncoding=UTF-8&useSSL=false"
export SPRING_DATASOURCE_USERNAME=dolphinscheduler
export SPRING_DATASOURCE_PASSWORD=dolphinscheduler

# Zookeeper配置
export REGISTRY_ZOOKEEPER_CONNECT_STRING="bigdatam10:2181,bigdatas20:2181,bigdatas30:2181"

# Hadoop配置
export HADOOP_HOME=/opt/module/hadoop
export HADOOP_CONF_DIR=/opt/module/hadoop/etc/hadoop
export SPARK_HOME=/opt/module/spark
export HIVE_HOME=/opt/module/hive

# 资源存储类型
export RESOURCE_STORAGE_TYPE=HDFS
export RESOURCE_UPLOAD_PATH=/dolphinscheduler
export FS_DEFAULTFS=hdfs://bigdatam10:9000
EOF

# 3. 修改application.yaml（数据库配置）
echo "[3/4] 修改application.yaml..."
cat > $DS_HOME/conf/application.yaml << 'EOF'
spring:
  datasource:
    driver-class-name: com.mysql.jdbc.Driver
    url: jdbc:mysql://bigdatam10:3306/dolphinscheduler?useUnicode=true&characterEncoding=UTF-8&useSSL=false
    username: dolphinscheduler
    password: dolphinscheduler
    hikari:
      minimum-idle: 5
      maximum-pool-size: 30
      idle-timeout: 600000
      max-lifetime: 1800000
      connection-timeout: 30000
      connection-test-query: SELECT 1

registry:
  type: zookeeper
  zookeeper:
    connect-string: bigdatam10:2181,bigdatas20:2181,bigdatas30:2181
    session-timeout: 60000
    connection-timeout: 15000
    retry-base-sleep-time: 1000
    retry-max-sleep-time: 30000
    retry-max-time: 5

master:
  listen-port: 5678
  fetch-command-num: 10
  pre-exec-threads: 10
  exec-threads: 100
  dispatch-task-number: 3
  host-selector: lower_weight
  heartbeat-interval: 10
  task-commit-retry-times: 5
  task-commit-interval: 1000
  state-wheel-interval: 5
  max-cpu-load-avg: -1
  reserved-memory: 0.3

worker:
  listen-port: 1234
  exec-threads: 100
  heartbeat-interval: 10
  host-weight: 100
  tenant-auto-create: true
  alert-listen-host: localhost
  alert-listen-port: 50052

alert:
  port: 50052

api:
  port: 12345
  context-path: /dolphinscheduler
  springdoc:
    api-docs:
      enabled: true
    swagger-ui:
      enabled: true
  audit:
    enabled: false
EOF

# 4. 创建HDFS目录
echo "[4/4] 创建HDFS目录..."
hdfs dfs -mkdir -p /dolphinscheduler/resources
hdfs dfs -mkdir -p /dolphinscheduler/log
hdfs dfs -chown -R dolphinscheduler:dolphinscheduler /dolphinscheduler
hdfs dfs -chmod -R 755 /dolphinscheduler

echo "=========================================="
echo "配置文件修改完成！"
echo "=========================================="
