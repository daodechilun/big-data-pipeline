#!/bin/bash
# =============================================================================
# 实验十：DolphinScheduler部署 - 数据库初始化脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "DolphinScheduler 数据库初始化"
echo "=========================================="

# 1. 登录MySQL创建数据库
echo "[1/4] 创建DolphinScheduler数据库..."
mysql -u root -p << 'EOF'
CREATE DATABASE dolphinscheduler DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
GRANT ALL PRIVILEGES ON dolphinscheduler.* TO 'dolphinscheduler'@'%' IDENTIFIED BY 'dolphinscheduler';
GRANT ALL PRIVILEGES ON dolphinscheduler.* TO 'dolphinscheduler'@'localhost' IDENTIFIED BY 'dolphinscheduler';
FLUSH PRIVILEGES;
EXIT;
EOF

# 2. 解压安装包
echo "[2/4] 解压安装包..."
cd /opt/module/dolphinscheduler
tar -zxvf apache-dolphinscheduler-3.1.8-bin.tar.gz
mv apache-dolphinscheduler-3.1.8-bin dolphinscheduler-bin

# 3. 初始化数据库
echo "[3/4] 初始化数据库..."
cd /opt/module/dolphinscheduler/dolphinscheduler-bin
sh tools/bin/upgrade-schema.sh

# 4. 验证数据库
echo "[4/4] 验证数据库表..."
mysql -u root -p -e "USE dolphinscheduler; SHOW TABLES;"

echo "=========================================="
echo "数据库初始化完成！"
echo "=========================================="
