#!/usr/bin/env bash
# IndexNow demo for OpenSEO PR #121 — run this in a Terminal you're screen-recording.
set -euo pipefail

MCP="http://localhost:3001/mcp"
DOMAIN="n0.ma"

bold() { printf "\033[1m%s\033[0m\n" "$1"; }
dim()  { printf "\033[2m%s\033[0m\n" "$1"; }
green(){ printf "\033[32m%s\033[0m\n" "$1"; }

mcp() {
  curl -s -m 30 -X POST "$MCP" \
    -H "Content-Type: application/json" \
    -H "Accept: application/json, text/event-stream" \
    -d "$1"
}

clear
bold "OpenSEO IndexNow — MCP demo (PR #121)"
dim  "Self-hosted OpenSEO, local_noauth. Two new tools: get_indexnow_key + submit_urls_indexnow."
echo

bold "1) Create a project (also PR #114: create_project MCP tool)"
CP=$(mcp '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"create_project","arguments":{"name":"IndexNow demo","domain":"'"$DOMAIN"'","locationCode":2504,"languageCode":"fr"}}}')
PID=$(echo "$CP" | python3 -c "import json,sys;print(json.load(sys.stdin)['result']['structuredContent']['project']['id'])")
green "   project created: $PID  (domain: $DOMAIN)"
echo

bold "2) get_indexnow_key"
KEYJSON=$(mcp '{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"get_indexnow_key","arguments":{"projectId":"'"$PID"'"}}}')
KEY=$(echo "$KEYJSON" | python3 -c "import json,sys;print(json.load(sys.stdin)['result']['structuredContent']['key'])")
LOC=$(echo "$KEYJSON" | python3 -c "import json,sys;print(json.load(sys.stdin)['result']['structuredContent']['keyLocation'])")
green "   key:         $KEY"
green "   keyLocation: $LOC"
echo
bold "   → Publish a file at that keyLocation containing exactly:"
echo "     $KEY"
echo
read -r -p "   Press Enter once the file is live (or skip to show the pending-validation path)... "
echo

bold "3) Verify the key file is served"
echo "   \$ curl $LOC"
curl -s -m 15 "$LOC" || true
echo
echo

bold "4) submit_urls_indexnow"
SUB=$(mcp '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"submit_urls_indexnow","arguments":{"projectId":"'"$PID"'","urls":["https://'"$DOMAIN"'/","https://'"$DOMAIN"'/formations-ia/"]}}}')
echo "$SUB" | python3 -c "
import json,sys
d=json.load(sys.stdin)['result']['structuredContent']
print('   host:      ', d['host'])
print('   submitted: ', d['submitted'])
print('   skipped:   ', d['skipped'])
print('   HTTP:      ', d['status'], '(200 = accepted, 202 = accepted / key validation pending)')
print('   ok:        ', d['ok'])
"
echo
green "Done — Bing/Yandex notified. Free, no DataForSEO credits."
