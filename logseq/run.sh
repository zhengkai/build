#!/usr/bin/env bash
set -ex

DIR="$(dirname "$(readlink -f "$0")")" && cd "$DIR" || exit 1

VER=$(../ver.sh logseq/logseq 2.0.4)
if ! [[ $VER =~ ^[0-9.]+$ ]]; then
	>&2 echo 'get version failed'
fi

APP_DIR="${HOME}/.logseq"

mkdir -p "$APP_DIR"

URL="https://github.com/logseq/logseq/releases/download/${VER}/Logseq-linux-x86_64-${VER}.AppImage"
IMG="${APP_DIR}/Logseq-linux-x64.AppImage"

curl "$URL" --output "$IMG"
sudo chmod +x "$IMG"

sudo cp "${DIR}/logseq.desktop" /usr/share/applications/
sudo chmod +x /usr/share/applications/logseq.desktop

sudo cp "${DIR}/logo.png" "${APP_DIR}/"

# sudo nautilus /usr/share/applications
