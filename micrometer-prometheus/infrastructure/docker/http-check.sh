#!/usr/bin/env bash
# HTTP health check for images without curl/wget (e.g. eclipse-temurin ships only bash).
# Exit code 0 if GET <path> on localhost:<port> answers HTTP 200, otherwise non-zero.
# Usage: http-check.sh <path> [port]   (port defaults to $SERVER_PORT of the container)
set -euo pipefail

path="$1"
port="${2:-$SERVER_PORT}"

# bash opens the TCP connection itself (/dev/tcp), no HTTP client needed.
exec 3<>"/dev/tcp/localhost/${port}"
printf 'GET %s HTTP/1.0\r\nHost: localhost\r\n\r\n' "${path}" >&3
head -1 <&3 | grep -q ' 200 '
