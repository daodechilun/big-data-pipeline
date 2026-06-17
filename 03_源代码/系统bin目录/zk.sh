#!/bin/bash

# 定义一个变量，方便以后改版本号只用改一处
ZOOKEEPER_HOME="/opt/module/zookeeper-3.6.1"

case $1 in
"start")
    echo "==================== 开始启动 Zookeeper 集群 ===================="
    for host in bigdatam10 bigdatas20 bigdatas30
    do
        echo "---------- 正在启动 $host 的 Zookeeper ----------"
        ssh $host "$ZOOKEEPER_HOME/bin/zkServer.sh start"
        # 等 2 秒，让启动信息打印完整
        sleep 2
    done
    echo "==================== Zookeeper 集群启动命令已下发 ===================="
    echo "提示：请等待 10-20 秒后，执行 'zk.sh status' 查看选举结果"
    ;;
"stop")
    echo "==================== 开始停止 Zookeeper 集群 ===================="
    for host in bigdatam10 bigdatas20 bigdatas30
    do
        echo "---------- 正在停止 $host 的 Zookeeper ----------"
        ssh $host "$ZOOKEEPER_HOME/bin/zkServer.sh stop"
        sleep 1
    done
    echo "==================== Zookeeper 集群已停止 ===================="
    ;;
"status")
    echo "==================== 查看 Zookeeper 集群状态 ===================="
    for host in bigdatam10 bigdatas20 bigdatas30
    do
        echo "---------- $host 的状态 ----------"
        ssh $host "$ZOOKEEPER_HOME/bin/zkServer.sh status"
        echo ""  # 空行，美观
    done
    ;;
*)
    echo "用法错误！正确用法："
    echo "  zk.sh start   # 启动集群"
    echo "  zk.sh stop    # 停止集群"
    echo "  zk.sh status  # 查看集群状态"
    ;;
esac
