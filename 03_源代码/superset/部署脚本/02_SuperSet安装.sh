#!/bin/bash
# =============================================================================
# 实验十一：SuperSet部署 - SuperSet安装脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "SuperSet 安装"
echo "=========================================="

# 1. 激活虚拟环境
echo "[1/5] 激活虚拟环境..."
source /opt/module/superset-venv/bin/activate

# 2. 安装依赖包
echo "[2/5] 安装依赖包..."
pip3 install apache-superset==3.1.0
pip3 install mysqlclient
pip3 install pymysql
pip3 install pyhive
pip3 install thrift
pip3 install sasl
pip3 install thrift-sasl

# 3. 安装可选依赖
echo "[3/5] 安装可选依赖..."
pip3 install gunicorn
pip3 install eventlet
pip3 install redis
pip3 install celery

# 4. 配置环境变量
echo "[4/5] 配置环境变量..."
cat >> ~/.bashrc << 'EOF'
# SuperSet
export FLASK_APP=superset
export SUPERSET_CONFIG_PATH=/opt/module/superset/superset_config.py
export PATH=/opt/module/superset-venv/bin:$PATH
EOF
source ~/.bashrc

# 5. 验证安装
echo "[5/5] 验证安装..."
python3 -c "import superset; print('SuperSet版本:', superset.__version__)"

echo "=========================================="
echo "SuperSet 安装完成！"
echo "=========================================="
