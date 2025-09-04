FROM ubuntu:24.04

# Download the requirements
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        python3 \
        ssh \
        openjdk-8-jdk \
        libbcprov-java \
        sudo \
        netcat-openbsd && \
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

RUN service ssh start && \ 
    groupadd -g 2025 hadoop && \
    useradd -m -u 2025 -g hadoop hadoop

# COPY hadoop file to /usr/local/hadoop
COPY hadoop /usr/local/hadoop
COPY scripts /home/hadoop/scripts
RUN chown -R "2025:2025" /home/hadoop/scripts && \
    chmod -R 744 /home/hadoop/scripts

USER hadoop
WORKDIR /home/hadoop

# Environment variable
ENV JAVA_HOME=/usr/lib/jvm/java-8-openjdk-amd64
ENV HADOOP_HOME=/usr/local/hadoop
ENV HADOOP_CONF_DIR=$HADOOP_HOME/etc/hadoop
ENV PATH=$PATH:$HADOOP_HOME/bin:$HADOOP_HOME/sbin

# MOUNT Volume
RUN mkdir -p /home/hadoop/hdfs/name && \
    mkdir -p /home/hadoop/hdfs/tmp && \
    mkdir -p /home/hadoop/hdfs/data 


VOLUME /home/hadoop/hdfs
VOLUME $HADOOP_HOME/etc/hadoop
