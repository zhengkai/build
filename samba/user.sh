#! /usr/bin/env bash

set -eu

password="$(pwgen -cns 15 1)"

FILE="$HOME/.ssh/samba.txt"

echo "$FILE"
echo "$password"

echo "$password" > "$FILE"
chmod 600 "$FILE"

if sudo pdbedit -L | grep -q "^$USER:"; then
    printf '%s\n%s\n' "$password" "$password" | sudo smbpasswd -s "$USER"
else
    printf '%s\n%s\n' "$password" "$password" | sudo smbpasswd -s -a "$USER"
fi

sudo service smbd restart
