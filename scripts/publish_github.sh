#!/bin/bash
set -e

PORT_ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PORT_ROOT"

git init -b main
git add .
git commit -m "Initial release: Homeworld (1999) Native iPadOS & iOS arm64 Port"
gh repo create Homeworld-Native-iPadOS-Port --public --source=. --remote=origin --push
