#!/bin/bash
# =============================================================================
# 实验十一：SuperSet部署 - Python环境准备脚本
# 执行节点：Master节点（bigdatam10）
# =============================================================================

echo "=========================================="
echo "SuperSet Python环境准备"
echo "=========================================="

# 1. 安装依赖包
echo "[1/6] 安装依赖包..."
sudo yum install -y gcc gcc-c++ make
sudo yum install -y openssl-devel bzip2-devel libffi-devel
sudo yum install -y zlib-devel readline-devel sqlite-devel
sudo yum install -y xz-devel tk-devel gdbm-devel
sudo yum install -y ncurses-devel wget

# 2. 下载Python3.8
echo "[2/6] 下载Python3.8..."
cd /opt/software
wget https://www.python.org/ftp/python/3.8.18/Python-3.8.18.tgz
tar -zxvf Python-3.8.18.tgz

# 3. 编译安装Python3.8
echo "[3/6] 编译安装Python3.8..."
cd Python-3.8.18
./configure --prefix=/opt/module/python38 --enable-optimizations
make -j4
sudo make install

# 4. 配置环境变量
echo "[4/6] 配置环境变量..."
cat >> ~/.bashrc << 'EOF'
# Python3.8
export PYTHON_HOME=/opt/module/python38
export PATH=$PYTHON_HOME/bin:$PATH
alias python3=/opt/module/python38/bin/python3
alias pip3=/opt/module/python38/bin/pip3
EOF
source ~/.bashrc

# 5. 验证Python安装
echo "[5/6] 验证Python安装..."
/opt/module/python38/bin/python3 --version
/opt/module/python38/bin/pip3 --version

# 6. 创建虚拟环境
echo "[6/6] 创建虚拟环境..."
/opt/module/python38/bin/python3 -m venv /opt/module/superset-venv

# 激活虚拟环境
source /opt/module/superset-venv/bin/activate

# 升级pip
pip3 install --upgrade pip

# 验证虚拟环境
echo "Python版本: $(python3 --version)"
echo "Pip版本: $(pip3 --version)"

echo "=========================================="
echo "Python环境准备完成！"
echo "=========================================="
