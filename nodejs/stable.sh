#!/usr/bin/env bash
set -e

cd "$(dirname "$(readlink -f "$0")")" || exit 1

VER=$(../ver.sh --lts nodejs/node v26.15.1)
echo ./download.sh "${VER#v}"
