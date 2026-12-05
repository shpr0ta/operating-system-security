#!/usr/bin/env bash
log=${1:-signal.log}
trap 'printf "SIGINT PID=%s\n" "$$" >> "$log"; exit 130' INT
trap 'printf "SIGTERM PID=%s\n" "$$" >> "$log"; exit 143' TERM
trap 'printf "EXIT PID=%s\n" "$$" >> "$log"' EXIT
while :; do printf 'tick PID=%s\n' "$$" >> "$log"; sleep 1; done
