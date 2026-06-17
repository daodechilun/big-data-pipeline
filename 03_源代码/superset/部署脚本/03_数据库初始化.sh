#!/bin/bash
# =============================================================================
# 实验十一：SuperSet部署 - 数据库初始化脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "SuperSet 数据库初始化"
echo "=========================================="

# 1. 创建SuperSet数据库
echo "[1/5] 创建SuperSet数据库..."
mysql -u root -p << 'EOF'
CREATE DATABASE superset DEFAULT CHARACTER SET utf8 DEFAULT COLLATE utf8_general_ci;
GRANT ALL PRIVILEGES ON superset.* TO 'superset'@'%' IDENTIFIED BY 'superset';
GRANT ALL PRIVILEGES ON superset.* TO 'superset'@'localhost' IDENTIFIED BY 'superset';
FLUSH PRIVILEGES;
EXIT;
EOF

# 2. 激活虚拟环境
echo "[2/5] 激活虚拟环境..."
source /opt/module/superset-venv/bin/activate

# 3. 创建配置文件
echo "[3/5] 创建配置文件..."
mkdir -p /opt/module/superset
cat > /opt/module/superset/superset_config.py << 'EOF'
import os

# 数据库配置
SQLALCHEMY_DATABASE_URI = 'mysql://superset:superset@bigdatam10:3306/superset'

# 密钥配置
SECRET_KEY = 'superset_secret_key_2026'

# 语言配置
BABEL_DEFAULT_LOCALE = 'zh'

# 时区配置
BABEL_DEFAULT_TIMEZONE = 'Asia/Shanghai'

# 禁用CSRF
WTF_CSRF_ENABLED = False

# 配置数据源
PREVENT_UNSAFE_DB_CONNECTIONS = False

# 配置Redis缓存
CACHE_CONFIG = {
    'CACHE_TYPE': 'redis',
    'CACHE_DEFAULT_TIMEOUT': 300,
    'CACHE_KEY_PREFIX': 'superset_',
    'CACHE_REDIS_HOST': 'bigdatam10',
    'CACHE_REDIS_PORT': 6379,
    'CACHE_REDIS_DB': 1,
}

# 配置Celery
class CeleryConfig:
    broker_url = 'redis://bigdatam10:6379/0'
    result_backend = 'redis://bigdatam10:6379/0'
    worker_prefetch_multiplier = 1
    task_acks_late = True

CELERY_CONFIG = CeleryConfig

# 配置日志
ENABLE_PROXY_FIX = True
ENABLE_CORS = True

# 配置图表
SUPERSET_WEBSERVER_PORT = 8088
SUPERSET_WEBSERVER_TIMEOUT = 60

# 配置数据源限制
PREVENT_UNSAFE_DB_CONNECTIONS = False
EOF

# 4. 初始化数据库
echo "[4/5] 初始化数据库..."
superset db upgrade

# 5. 创建管理员用户
echo "[5/5] 创建管理员用户..."
export FLASK_APP=superset
superset fab create-admin \
    --username admin \
    --firstname Admin \
    --lastname User \
    --email admin@superset.com \
    --password admin123

# 初始化角色和权限
superset init

echo "=========================================="
echo "数据库初始化完成！"
echo "=========================================="
