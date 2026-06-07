#!/bin/sh
CONFIG_FILE="/usr/share/nginx/html/config.json"
BASE_URL=${REQUEST_BASE_URL:-"http://localhost:3000"}

echo "{\"baseUrl\": \"$BASE_URL\"}" > $CONFIG_FILE
