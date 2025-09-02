FROM ubuntu:24.04

RUN apt-get update && apt-get install -y \
    lua5.4 \
    lua5.4-dev \
    luarocks \
    build-essential \
    git \
    wget

WORKDIR /workspace
