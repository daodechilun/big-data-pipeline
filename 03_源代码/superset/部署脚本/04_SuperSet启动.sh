#!/bin/bash
# =============================================================================
# 实验十一：SuperSet部署 - SuperSet启动脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "SuperSet 启动"
echo "=========================================="

# 1. 激活虚拟环境
echo "[1/3] 激活虚拟环境..."
source /opt/module/superset-venv/bin/activate

# 2. 启动SuperSet
echo "[2/3] 启动SuperSet..."
superset run -h 0.0.0.0 -p 8088 --with-threads --reload --debugger &

# 3. 等待启动
echo "[3/3] 等待SuperSet启动..."
sleep 10

# 4. 验证启动
echo "=========================================="
echo "验证SuperSet启动..."
echo "=========================================="

# 检查进程
echo "SuperSet进程:"
ps aux | grep superset | grep -v grep

# 检查端口
echo "SuperSet端口:"
netstat -tlnp | grep 8088

echo "=========================================="
echo "SuperSet Web UI: http://bigdatam10:8088"
echo "默认用户名: admin"
echo "默认密码: admin123"
echo "=========================================="
