#! /usr/bin/env bash

curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y

ENV_FILE="$HOME/.config/env"
if ! grep -q 'cargo' "$ENV_FILE" 2>/dev/null; then
	{
		echo;
		echo 'source "$HOME/.cargo/env"';
	} >> "$ENV_FILE"
fi
