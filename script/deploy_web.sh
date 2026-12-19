#!/usr/bin/env bash
set -euo pipefail

source="/home/"${SUDO_USER:-$USER}"/cloud-ops/web/index.html"
dest="/var/www/cloud-ops"

if [[ "$EUID" -ne 0 ]]; then
echo "please run with root previlages">&2
exit 1
fi

if [[ ! -f "$source" ]]; then
echo "$source not found">&2
exit 1
fi

if [[ ! -d "$dest" ]]; then
echo "$dest not found">&2
exit 1
fi
cp "$source" "$dest"
chmod 644 "$dest"/index.html
restorecon -Rv "$dest"/index.html
echo "FIle updated!"
nginx -t
echo "config tested!: ok"
systemctl reload nginx

if [[ ! -d /var/backups/cloud-ops ]]; then
mkdir -p /var/backups/cloud-ops
fi

backup_file="$(date '+%y-%m-%d_%H%M%S').tar.gz"
tar -czf /var/backups/cloud-ops/"$backup_file" /var/www/cloud-ops/index.html /etc/nginx/conf.d/cloud-ops/cloud-ops.conf
if [[ ! -s /var/backups/cloud-ops/"$backup_file" ]]; then
echo "Backup file not found">&2
exit 1
else echo "Backup successful!"
echo "$(ls -l /var/backups/cloud-ops/)"
fi

find /var/backups/cloud-ops -type f -name "*.tar.gz" -mtime +7  -exec rm -r {} \;
echo "//log files older than 7 days will be removed//"
