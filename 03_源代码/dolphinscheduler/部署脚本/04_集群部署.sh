#!/bin/bash
# =============================================================================
# 实验十：DolphinScheduler部署 - 集群部署脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "DolphinScheduler 集群部署"
echo "=========================================="

DS_HOME=/opt/module/dolphinscheduler/dolphinscheduler-bin

# 1. 停止服务（如果已启动）
echo "[1/5] 停止现有服务..."
sh $DS_HOME/bin/stop-all.sh 2>/dev/null

# 2. 部署Master服务
echo "[2/5] 部署Master服务..."
sh $DS_HOME/bin/dolphinscheduler-daemon.sh start master-server

# 3. 部署Worker服务（所有节点）
echo "[3/5] 部署Worker服务..."
ssh bigdatas20 "su - dolphinscheduler -c 'cd $DS_HOME && sh bin/dolphinscheduler-daemon.sh start worker-server'"
ssh bigdatas30 "su - dolphinscheduler -c 'cd $DS_HOME && sh bin/dolphinscheduler-daemon.sh start worker-server'"

# 4. 部署API服务
echo "[4/5] 部署API服务..."
sh $DS_HOME/bin/dolphinscheduler-daemon.sh start api-server

# 5. 部署Alert服务
echo "[5/5] 部署Alert服务..."
sh $DS_HOME/bin/dolphinscheduler-daemon.sh start alert-server

# 6. 验证服务状态
echo "=========================================="
echo "验证服务状态..."
echo "=========================================="

# 检查Master进程
echo "Master进程:"
jps | grep MasterServer

# 检查Worker进程
echo "Worker进程:"
ssh bigdatas20 "jps | grep WorkerServer"
ssh bigdatas30 "jps | grep WorkerServer"

# 检查API进程
echo "API进程:"
jps | grep ApiApplicationServer

# 检查Alert进程
echo "Alert进程:"
jps | grep AlertServer

# 检查Web UI
echo "=========================================="
echo "DolphinScheduler Web UI: http://bigdatam10:12345/dolphinscheduler"
echo "默认用户名: admin"
echo "默认密码: dolphinscheduler123"
echo "=========================================="
