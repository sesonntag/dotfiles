#!/bin/bash
#
#*******************************************************************************
# Title: backup_home_to_synology.sh
# Description: copy files from users dir to Synology DiskStation NAS
# Author: Sebastian Sonntag
# Date: 2026-12-30
# License: MIT
#*******************************************************************************

set -euo pipefail

SOURCE="${HOME}/"
TARGET="duke@192.168.2.47:/volume1/home/backups/mac_book_pro/"

EXCLUDES=(
    ".*"
    "Dokumente"
    "Library"
    "Schreibtisch"
)

# Array in einzelne --exclude=<muster> Argumente umwandeln
EXCLUDE_ARGS=()
for pattern in "${EXCLUDES[@]}"; do
    EXCLUDE_ARGS+=("--exclude=${pattern}")
done

echo "*************************************************************************"
echo "Syncing now: $SOURCE -> $TARGET"

rsync -ahxv --info=progress2 --delete \
    "${EXCLUDE_ARGS[@]}" \
    -e ssh \
    "$@" \
    "$SOURCE" "$TARGET"

echo "-------------------------------------------------------------------------"
echo "Successful. All files have been synced correctly."
echo "*************************************************************************"
