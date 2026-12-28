#!/usr/bin/env bash
set -ex

SRC_PATH='/usr/local/src'

cd "$(dirname "$(readlink -f "$0")")" || exit 1
GOBIN_VER=$(../ver.sh golang/go go1.27.5)
GOBIN_VER=${GOBIN_VER#go}

if [ -z "$GOBIN_VER" ]; then
	>&2 echo 'can not detect go version'
	exit 1
fi

cd "$SRC_PATH"
if ! [ "$PWD" == "$SRC_PATH" ]; then
	echo 'can enter dir '$SRC_PATH >&2
	exit
fi

GOBIN_NAME="go${GOBIN_VER}.linux-amd64.tar.gz"
GOBIN_FILE="$SRC_PATH/$GOBIN_NAME"
if ! [ -e "$GOBIN_FILE" ]; then
	wget "https://dl.google.com/go/$GOBIN_NAME" -O "$GOBIN_FILE"
fi

GOBIN_DIR="$SRC_PATH/gobin$GOBIN_VER"
if ! [ -e "$GOBIN_DIR/LICENSE" ]; then
	mkdir -p "$GOBIN_DIR"
	tar -xf "$GOBIN_FILE" -C "$GOBIN_DIR" --strip-components=1
fi

GOSRC_DIR="$SRC_PATH/go$GOBIN_VER"
if [ ! -e "$GOSRC_DIR" ]; then
	git clone --depth 1 --branch "go$GOBIN_VER" https://github.com/golang/go "$GOSRC_DIR"
fi

cd "$GOSRC_DIR/src"
GOROOT_BOOTSTRAP=$GOBIN_DIR ./clean.bash || :
GOROOT_BOOTSTRAP=$GOBIN_DIR ./all.bash
