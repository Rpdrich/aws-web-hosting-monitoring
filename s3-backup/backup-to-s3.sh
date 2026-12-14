#!/bin/bash

set -euo pipefail

# Configure these values before running
BUCKET="${BACKUP_BUCKET:?Set BACKUP_BUCKET environment variable}"
REGION="${AWS_REGION:-ap-south-1}"

BACKUP_DIR="/home/ec2-user/backups"
TIMESTAMP=$(date +%Y-%m-%d-%H-%M-%S)
HOSTNAME=$(hostname)
ARCHIVE="ec2-backup-${HOSTNAME}-${TIMESTAMP}.tar.gz"

mkdir -p "$BACKUP_DIR"

echo "Starting EC2 backup..."

sudo tar -czf "$BACKUP_DIR/$ARCHIVE" \
    -C / etc/nginx var/log/nginx

echo "Uploading backup to S3..."

aws s3 cp "$BACKUP_DIR/$ARCHIVE" \
    "s3://$BUCKET/ec2-backups/$ARCHIVE" \
    --region "$REGION"

echo "Backup completed successfully!"
echo "Backup file: $ARCHIVE"
