#!/bin/bash
set -e

echo "Stopping DataNode..."
$HADOOP_HOME/bin/hdfs --daemon stop datanode

echo "Stopping NodeManager..."
$HADOOP_HOME/bin/yarn --daemon stop nodemanager

echo "DataNode services stopped successfully!"

exec "$@"