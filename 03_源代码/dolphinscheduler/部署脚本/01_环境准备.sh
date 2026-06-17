#!/bin/bash
# =============================================================================
# 实验十：DolphinScheduler部署 - 环境准备脚本
# 执行节点：所有节点（bigdatam10, bigdatas20, bigdatas30）
# =============================================================================

echo "=========================================="
echo "DolphinScheduler 环境准备"
echo "=========================================="

# 1. 安装依赖（所有节点）
echo "[1/6] 安装依赖包..."
sudo yum install -y mysql-devel
sudo yum install -y python3
sudo yum install -y java-1.8.0-openjdk java-1.8.0-openjdk-devel

# 2. 配置JAVA_HOME（所有节点）
echo "[2/6] 配置JAVA_HOME..."
cat >> ~/.bashrc << 'EOF'
export JAVA_HOME=/usr/lib/jvm/java-1.8.0-openjdk
export PATH=$JAVA_HOME/bin:$PATH
EOF
source ~/.bashrc

# 3. 创建dolphinscheduler用户（所有节点）
echo "[3/6] 创建dolphinscheduler用户..."
sudo useradd dolphinscheduler
echo "dolphinscheduler" | sudo passwd --stdin dolphinscheduler

# 4. 配置sudo免密（所有节点）
echo "[4/6] 配置sudo免密..."
echo "dolphinscheduler ALL=(ALL) NOPASSWD: NOPASSWD: ALL" | sudo tee /etc/sudoers.d/dolphinscheduler
sudo chmod 440 /etc/sudoers.d/dolphinscheduler

# 5. 配置SSH免密登录（Master节点执行）
echo "[5/6] 配置SSH免密登录..."
if [ "$(hostname)" = "bigdatam10" ]; then
    su - dolphinscheduler -c "
        ssh-keygen -t rsa -P '' -f ~/.ssh/id_rsa
        ssh-copy-id dolphinscheduler@bigdatam10
        ssh-copy-id dolphinscheduler@bigdatas20
        ssh-copy-id dolphinscheduler@bigdatas30
    "
fi

# 6. 创建安装目录（Master节点）
echo "[6/6] 创建安装目录..."
if [ "$(hostname)" = "bigdatam10" ]; then
    sudo mkdir -p /opt/module/dolphinscheduler
    sudo chown -R dolphinscheduler:dolphinscheduler /opt/module/dolphinscheduler
fi

echo "=========================================="
echo "环境准备完成！"
echo "=========================================="
