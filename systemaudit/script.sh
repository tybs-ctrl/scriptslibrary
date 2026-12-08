#!/bin/bash

timestamp=$(date "+%Y-%m-%d %H:%M:%S")
host=$(hostname)
os=$(uname -a)
users=$(who -q)
services=$(systemctl list-units --type=service --state=running)
network=$(ip addr)
storage=$(df -h)
errors=$(dmesg | grep -E 'ERROR|WARN|fail')

report=$(cat << EOF
Host: $host
Timestamp: $timestamp
OS: $os
Users: $users
Services: $services
Network: $network
Storage: $storage
Errors: $errors
EOF
)

echo "$report" > audit_report.txt