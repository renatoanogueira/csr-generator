#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BASE_CNF="$SCRIPT_DIR/san-template.cnf"
TEMP_CNF=$(mktemp /tmp/csr-XXXXXX.cnf)
trap 'rm -f "$TEMP_CNF"' EXIT

# --- Read base config and display to user ---
echo ""
echo "=== CSR Generator ==="
echo ""
echo "Base parameters (san-template.cnf):"
grep -E "^\s*(C|ST|L|O|OU)\s*=" "$BASE_CNF" | sed 's/^/  /'
echo ""

# --- CN ---
read -rp "CN (Common Name, e.g. MY-SERVER): " CN
[[ -z "$CN" ]] && { echo "Error: CN cannot be empty."; exit 1; }

# --- DNS entries ---
DNS_ENTRIES="DNS.1 = $CN"
IDX=2
while true; do
    read -rp "DNS.$IDX (leave empty to finish): " EXTRA_DNS
    [[ -z "$EXTRA_DNS" ]] && break
    DNS_ENTRIES+=$'\n'"DNS.$IDX = $EXTRA_DNS"
    ((IDX++))
done

# --- Build temporary CNF ---
grep -v "^#\|email\." "$BASE_CNF" | sed "s/CN = .*/CN = $CN/" > "$TEMP_CNF"

# Replace alt_names section
python3 - "$TEMP_CNF" "$DNS_ENTRIES" <<'PY'
import sys, re

cnf_path = sys.argv[1]
dns_block = sys.argv[2]

with open(cnf_path) as f:
    content = f.read()

content = re.sub(
    r'(\[ alt_names \]).*',
    r'\1\n' + dns_block,
    content,
    flags=re.DOTALL
)

with open(cnf_path, 'w') as f:
    f.write(content)
PY

echo ""
echo "--- Generated config ---"
cat "$TEMP_CNF"
echo "------------------------"
echo ""

# --- Private key ---
KEY_FILE="$SCRIPT_DIR/$CN.key"
CSR_FILE="$SCRIPT_DIR/$CN.csr"

if [[ -f "$KEY_FILE" ]]; then
    read -rp "Key $CN.key already exists. Reuse it? (y/N): " REUSE
    [[ "$REUSE" != "y" && "$REUSE" != "Y" ]] && openssl genrsa -out "$KEY_FILE" 2048
else
    openssl genrsa -out "$KEY_FILE" 2048
fi

# --- Generate CSR ---
openssl req -new \
    -key "$KEY_FILE" \
    -out "$CSR_FILE" \
    -config "$TEMP_CNF"

# --- Verify ---
echo ""
echo "=== CSR generated: $CN.csr ==="
openssl req -text -noout -in "$CSR_FILE" | grep -A 20 "Subject:"
echo ""
echo "Files created in: $SCRIPT_DIR"
echo "  $CN.key"
echo "  $CN.csr"
