#!/usr/bin/env bash
set -e

FILE="/usr/local/lib/libstderred.so"
if [ -f "$FILE" ]; then
	exit
fi

cd /usr/local/src

if [ ! -d stderred ]; then
	git clone https://github.com/ku1ik/stderred.git
fi
cd stderred

sudo apt-get install build-essential cmake

make 64

SO="lib64/libstderred.so"
if [ ! -f "$SO" ]; then
	>&2 echo build failed
	exit
fi

strip "$SO"
sudo cp "$SO" "$FILE"
