#!/usr/bin/env bash

DIR="$(dirname "$(readlink -f "$0")")"
VER=$("${DIR}/../ver.sh" protocolbuffers/protobuf-go v1.36.12)

go install "google.golang.org/protobuf/cmd/protoc-gen-go@${VER}"

hash -r
echo
protoc-gen-go --version
