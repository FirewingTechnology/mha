#!/bin/bash

# ==============================================================================
# MongoDB Restore Script
# Usage: ./restore_mongo.sh <path_to_backup_tar_gz>
# Note: You must set MONGO_URI in your environment or .env file before running.
# ==============================================================================

if [ -z "$1" ]; then
  echo "Usage: $0 <path_to_backup_tar_gz>"
  exit 1
fi

BACKUP_FILE=$1

# Load environment variables if .env exists
if [ -f .env ]; then
  source .env
fi

if [ -z "$MONGO_URI" ]; then
  echo "Error: MONGO_URI is not set."
  echo "Please set it in your environment or .env file."
  exit 1
fi

if [ ! -f "$BACKUP_FILE" ]; then
  echo "Error: Backup file not found: $BACKUP_FILE"
  exit 1
fi

# Extract
TEMP_DIR=$(mktemp -d)
echo "Extracting backup to temporary directory $TEMP_DIR..."
tar -xzvf "$BACKUP_FILE" -C "$TEMP_DIR"

# The tar file contains the original directory structure, e.g., backups/mongo_xxx/
EXTRACTED_BACKUP_DIR=$(find "$TEMP_DIR" -maxdepth 2 -type d -name "mongo_*" | head -n 1)

if [ -z "$EXTRACTED_BACKUP_DIR" ]; then
  echo "Error: Could not find extracted backup directory."
  rm -rf "$TEMP_DIR"
  exit 1
fi

echo "Starting restore from $EXTRACTED_BACKUP_DIR..."

mongorestore --uri="$MONGO_URI" --drop "$EXTRACTED_BACKUP_DIR"

if [ $? -eq 0 ]; then
  echo "✅ Restore completed successfully."
else
  echo "❌ Restore failed."
fi

# Clean up
rm -rf "$TEMP_DIR"
echo "🧹 Cleaned up temporary files."
