#! /usr/bin/env bash

set -e

VER=$(curl -s -H "Accept: application/vnd.github.v3+json" \
	https://api.github.com/repos/htop-dev/htop/releases \
	| jq -r '.[0].tag_name')

# VER="3.5.3"

sudo apt install -y libncursesw5-dev autotools-dev autoconf automake build-essential

SUFFIX="${VER}.tar.gz"
SRC_DIR='/usr/local/src'
FILE="${SRC_DIR}/htop-v${SUFFIX}"
SRC_DIR='/usr/local/src'
FILE_DIR="${SRC_DIR}/htop-v${VER}"

set -x

cd "$SRC_DIR"

wget "https://github.com/htop-dev/htop/archive/refs/tags/${SUFFIX}" -O "$FILE"

mkdir -p "$FILE_DIR"
tar -xf "${FILE}" -C "$FILE_DIR" --strip-components=1

cd "$FILE_DIR"

./autogen.sh
./configure
make -j"$(nproc)"
sudo make install
hash -r
