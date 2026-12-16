#!/usr/bin/env bash

sudo apt install -y samba

CONF="/etc/samba/smb.conf"

sudo sed -i "s#map to guest = bad user#map to guest = never#" "$CONF"

if ! grep -qF 'smb3 directory leases' "$CONF"; then
	sudo sed -i '/^\[global\]/a\    smb3 directory leases = no' "$CONF"
fi
