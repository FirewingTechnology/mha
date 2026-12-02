#!/bin/bash

# ==============================================================================
# MongoDB Backup Script
# Usage: ./backup_mongo.sh
# Note: You must set MONGO_URI in your environment or .env file before running.
# ==============================================================================

# Load environment variables if .env exists
if [ -f .env ]; then
  source .env
fi

if [ -z "$MONGO_URI" ]; then
  echo "Error: MONGO_URI is not set."
  echo "Please set it in your environment or .env file."
  exit 1
fi

BACKUP_DIR="backups/mongo_$(date +%Y%m%d_%H%M%S)"
echo "Starting backup to $BACKUP_DIR..."

mongodump --uri="$MONGO_URI" --out="$BACKUP_DIR"

if [ $? -eq 0 ]; then
  echo "✅ Backup completed successfully: $BACKUP_DIR"
  
  # Compress backup
  tar -czvf "${BACKUP_DIR}.tar.gz" "$BACKUP_DIR"
  rm -rf "$BACKUP_DIR"
  echo "📦 Backup compressed: ${BACKUP_DIR}.tar.gz"
else
  echo "❌ Backup failed."
  exit 1
fi
