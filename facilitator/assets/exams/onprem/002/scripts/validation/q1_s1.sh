#!/bin/bash
ns=default
source /tmp/exam-assets/scripts/shared/lib.sh
cd /tmp/exam
awk '/^\[/ {s=$0} /^Requires=/ {a=(s=="[Unit]" && $0=="Requires=containerd.service")} /^After=/ {b=(s=="[Unit]" && $0=="After=containerd.service")} /^Restart=/ {c=(s=="[Service]" && $0=="Restart=on-failure")} /^RestartSec=/ {d=(s=="[Service]" && $0~/^RestartSec=5s?$/)} END {exit !(a&&b&&c&&d)}' 10-runtime.conf
