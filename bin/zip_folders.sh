#!/bin/zsh
#
#*******************************************************************************
# Title: zip_folders.sh
# Description: Archives each subfolder individually into an uncompressed ZIP
#              file, verifies integrity, and deletes the original folder.
# Author: Sebastian Sonntag
# Date: 2026-12-20
# License: MIT
#*******************************************************************************

DRY_RUN=false
TARGET_DIR=""

# Helper function to format kilobytes into a human-readable string
format_kb() {
    awk -v kb="$1" 'BEGIN {
        if (kb >= 1073741824) printf "%.2f TB", kb / 1073741824;
        else if (kb >= 1048576) printf "%.2f GB", kb / 1048576;
        else if (kb >= 1024) printf "%.2f MB", kb / 1024;
        else printf "%d KB", kb;
    }'
}

# Parse command-line arguments
while [[ $# -gt 0 ]]; do
    case "$1" in
        --dry-run|-n)
            DRY_RUN=true
            shift
            ;;
        -*)
            echo "Error: Unknown option '$1'."
            echo "Usage: $0 [--dry-run|-n] /path/to/folders"
            exit 1
            ;;
        *)
            if [[ -z "$TARGET_DIR" ]]; then
                TARGET_DIR="$1"
            else
                echo "Error: Multiple target paths provided ('$TARGET_DIR' and '$1')."
                echo "Usage: $0 [--dry-run|-n] /path/to/folders"
                exit 1
            fi
            shift
            ;;
    esac
done

# Check if a target path argument was provided
if [[ -z "$TARGET_DIR" ]]; then
    echo "Error: Please provide a target path."
    echo "Usage: $0 [--dry-run|-n] /path/to/folders"
    exit 1
fi

# Verify that the provided path exists and is a directory
if [[ ! -d "$TARGET_DIR" ]]; then
    echo "Error: Directory '$TARGET_DIR' does not exist."
    exit 1
fi

# Check if zip and unzip are installed
for cmd in zip unzip; do
    if ! command -v "$cmd" &> /dev/null; then
        echo "Error: '$cmd' is not installed. Please install it first (e.g., sudo apt install $cmd)."
        exit 1
    fi
done

# Change into the target directory to avoid storing full absolute paths in the ZIP
cd "$TARGET_DIR" || exit 1

# Enable null_glob in zsh so the loop safely skips if no subdirectories exist
setopt local_options null_glob

# Check if there are any subdirectories at all
dirs=(*/)
if (( ${#dirs[@]} == 0 )); then
    echo "No subdirectories found in '$TARGET_DIR'."
    exit 0
fi

# Initialize counters for dry-run summary
total_kb=0
processed_count=0

if [[ "$DRY_RUN" == true ]]; then
    echo "=== DRY RUN MODE: No files will be zipped or deleted ==="
fi

# Iterate through all subdirectories
for dir in "${dirs[@]}"; do
    # Remove the trailing slash (/)
    folder_name="${dir%/}"
    zip_name="${folder_name}.zip"

    echo "------------------------------------------------"
    echo "Processing folder: $folder_name"

    # Safety check: skip if a ZIP file with the same name already exists
    if [[ -e "$zip_name" ]]; then
        echo "Skipping '$folder_name': '$zip_name' already exists."
        continue
    fi

    # Handle dry-run output including folder size calculation and total sum
    if [[ "$DRY_RUN" == true ]]; then
        folder_size=$(du -sh -- "$folder_name" 2>/dev/null | cut -f1)
        folder_kb=$(du -sk -- "$folder_name" 2>/dev/null | cut -f1)
        
        if [[ "$folder_kb" =~ ^[0-9]+$ ]]; then
            (( total_kb += folder_kb ))
        fi
        (( processed_count++ ))

        echo "[DRY RUN] Folder size: ${folder_size:-unknown}"
        echo "[DRY RUN] Would create archive: '$zip_name' (no compression)"
        echo "[DRY RUN] Would verify integrity: unzip -t -q '$zip_name'"
        echo "[DRY RUN] Would delete folder: '$folder_name'"
        continue
    fi

    # Archive: -r (recursive), -0 (no compression / store only), -q (quiet)
    if zip -r -0 -q "$zip_name" "$folder_name"; then
        echo "Archive created: $zip_name. Starting integrity check..."

        # Verify: unzip -t tests all files in the archive for errors
        if unzip -t -q "$zip_name" > /dev/null 2>&1; then
            echo "Verification successful! Removing original folder: $folder_name"
            rm -rf -- "$folder_name"
        else
            echo "ERROR: Integrity check failed for '$zip_name'!"
            echo "Keeping original folder. Removing corrupted ZIP file."
            rm -f -- "$zip_name"
        fi
    else
        echo "ERROR: Failed to zip '$folder_name'. Keeping original folder."
        # Clean up partially created/corrupted ZIP file if it exists
        [[ -f "$zip_name" ]] && rm -f -- "$zip_name"
    fi
done

echo "------------------------------------------------"
if [[ "$DRY_RUN" == true ]]; then
    total_human=$(format_kb "$total_kb")
    
    # Get available disk space on the target filesystem in kilobytes (POSIX format via -P)
    avail_kb=$(df -Pk . 2>/dev/null | awk 'NR==2 {print $4}')
    
    echo "Dry run complete! No changes were made."
    echo "Folders to archive: $processed_count"
    echo "Estimated total size: $total_human"

    if [[ "$avail_kb" =~ ^[0-9]+$ ]]; then
        avail_human=$(format_kb "$avail_kb")
        echo "Available disk space: $avail_human"
        
        if (( avail_kb > total_kb )); then
            remaining_human=$(format_kb $(( avail_kb - total_kb )))
            echo "Disk space check: OK (~$remaining_human remaining during peak usage)"
        else
            shortage_human=$(format_kb $(( total_kb - avail_kb )))
            echo "WARNING: Insufficient disk space! Short by approximately $shortage_human."
        fi
    else
        echo "Disk space check: Could not determine available free space."
    fi
else
    echo "Done!"
fi
