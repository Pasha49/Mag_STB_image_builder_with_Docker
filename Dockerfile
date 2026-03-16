FROM ubuntu:16.04

ENV DEBIAN_FRONTEND=noninteractive

RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get install -y \
    mtd-utils \
    lib32z1 \
    lib32stdc++6 \
    libc6:i386 \
    gnupg2 \
    tar \
    wget \
    curl \
    gawk \
    sed \
    bash \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

CMD ["bash", "--version"]
