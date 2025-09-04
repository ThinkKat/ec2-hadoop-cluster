#!/bin/bash
set -e

echo "Stopping NameNode..."
$HADOOP_HOME/bin/hdfs --daemon stop namenode

echo "Stopping ResourceManager..."
$HADOOP_HOME/bin/yarn --daemon stop resourcemanager

echo "Stopping Job history server..."
$HADOOP_HOME/bin/mapred --daemon stop historyserver

echo "Hadoop services stopped successfully!"

exec "$@"