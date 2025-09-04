#!/bin/bash
set -e

# Format NameNode if not already formatted and hdfs metadata are already created
if [ ! -f /home/hadoop/hdfs/tmp/namenode-formatted ]; then
    echo "Formatting NameNode..."
    $HADOOP_HOME/bin/hdfs namenode -format -force
    touch /home/hadoop/hdfs/tmp/namenode-formatted
fi

echo "Starting NameNode..."
$HADOOP_HOME/bin/hdfs --daemon start namenode

# NameNode RPC 서비스가 완전히 준비될 때까지 대기
echo "Waiting for NameNode RPC service to be ready..."
timeout=300  # 5분 대기
elapsed=0

while [ $elapsed -lt $timeout ]; do
    if nc -z localhost 9000 && $HADOOP_HOME/bin/hdfs dfsadmin -safemode leave 2>/dev/null; then
        echo "NameNode RPC service is ready!"
        break
    fi
    echo "NameNode not fully ready yet, waiting... (${elapsed}s/${timeout}s)"
    sleep 10
    elapsed=$((elapsed + 10))
done

if [ $elapsed -ge $timeout ]; then
    echo "ERROR: NameNode failed to initialize within ${timeout} seconds"
    exit 1
fi

echo "Starting ResourceManager..."
$HADOOP_HOME/bin/yarn --daemon start resourcemanager

echo "Starting Job history server..."
$HADOOP_HOME/bin/mapred --daemon start historyserver

echo "Hadoop services started successfully!"

exec "$@"
