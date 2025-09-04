#!/bin/bash
set -e

echo "Waiting for NameNode to be ready..."
timeout=300
elapsed=0

while [ $elapsed -lt $timeout ]; do
    if nc -z namenode 9000; then
        # NameNode가 safe mode에서 벗어났는지도 확인
        if timeout 10 $HADOOP_HOME/bin/hdfs dfsadmin -safemode get 2>/dev/null | grep -q "OFF"; then
            echo "NameNode is fully ready!"
            break
        fi
    fi
    echo "NameNode not ready yet, waiting... (${elapsed}s/${timeout}s)"
    sleep 10
    elapsed=$((elapsed + 10))
done

# if [ ! -f /tmp/namenode-formatted ]; then
#     echo "Formatting NameNode..."
#     $HADOOP_HOME/bin/hdfs namenode -format -force
#     touch /tmp/namenode-formatted
# fi

echo "Starting DataNode..."
$HADOOP_HOME/bin/hdfs --daemon start datanode

echo "Starting NodeManager..."
$HADOOP_HOME/bin/yarn --daemon start nodemanager

echo "DataNode services started successfully!"

exec "$@"