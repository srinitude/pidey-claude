#!/bin/bash
set -euo pipefail

jq -n '{
  decision: "block",
  reason: "Project and local Claude Code settings are locked in this repo to protect the Pi-style prompt and instruction surface."
}'
