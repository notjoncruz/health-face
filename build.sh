#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

connectiq="$HOME/Library/Application Support/Garmin/ConnectIQ"
sdk="$(cat "$connectiq/current-sdk.cfg")"
export JAVA_HOME="${JAVA_HOME:-$(mise where java@temurin-17)}"
export PATH="$JAVA_HOME/bin:$PATH"
device=epix2pro47mm
key="$HOME/.connectiq/developer_key.der"

if [ ! -f "$key" ]; then
    mkdir -p -m 700 "$(dirname "$key")"
    openssl genrsa 4096 2>/dev/null | openssl pkcs8 -topk8 -inform PEM -outform DER -nocrypt -out "$key.new"
    chmod 600 "$key.new"
    mv -n "$key.new" "$key"
fi

mkdir -p bin
case "${1:-watch}" in
    watch) "$sdk/bin/monkeyc" -f monkey.jungle -d "$device" -y "$key" -o bin/HealthFace.prg -r -w ;;
    sim|test)
        unit_tests=()
        [ "$1" = test ] && unit_tests=(-t)
        "$sdk/bin/monkeyc" -f monkey.jungle -d "$device" -y "$key" -o "bin/HealthFace-$1.prg" -w ${unit_tests[@]+"${unit_tests[@]}"}
        open "$sdk/bin/ConnectIQ.app"
        sleep 5
        "$sdk/bin/monkeydo" "bin/HealthFace-$1.prg" "$device" ${unit_tests[@]+"${unit_tests[@]}"}
        ;;
    store) "$sdk/bin/monkeyc" -e -f monkey.jungle -y "$key" -o bin/HealthFace.iq -r -w ;;
    *) echo "Usage: ./build.sh [watch|sim|test|store]" >&2; exit 1 ;;
esac
