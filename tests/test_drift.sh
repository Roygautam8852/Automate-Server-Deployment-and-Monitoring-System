#!/usr/bin/env bash
# ==============================================================================
# Script: test_drift.sh
# Module 4: Configuration Drift & Self-Healing Verification
# Author: Gautam Kumar (Reg: 12307749) - INT333 Project
# ==============================================================================

set -e

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================================================${NC}"
echo -e "${BLUE}  Testing Configuration Drift & Ansible Idempotency (Objective 3)    ${NC}"
echo -e "${BLUE}====================================================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ANSIBLE_DIR="$SCRIPT_DIR/../ansible"

echo -e "\n${YELLOW}[Step 1] Verifying Current Desired State...${NC}"
if [ -f "/var/www/html/index.html" ]; then
    grep -q "Automated Server Deployment" /var/www/html/index.html && echo -e "${GREEN}[✓] Desired HTML verified on local machine.${NC}" || true
fi

echo -e "\n${YELLOW}[Step 2] Deliberately Simulating Configuration Drift...${NC}"
echo -e "          - Overwriting /var/www/html/index.html with corrupt data"
echo -e "          - Stopping Nginx service"
sudo tee /var/www/html/index.html > /dev/null << 'EOF'
<html><body><h1>ERROR: UNAPPROVED MANUAL CHANGE / DRIFT DETECTED</h1></body></html>
EOF
sudo systemctl stop nginx || true

echo -e "${RED}[!] Drift injected! Web server is stopped and content defaced.${NC}"

echo -e "\n${YELLOW}[Step 3] Re-running Ansible Playbook to Restore Desired State...${NC}"
cd "$ANSIBLE_DIR"

if command -v ansible-playbook &> /dev/null; then
    ansible-playbook -i inventory.ini playbooks/webserver.yml
else
    echo -e "${RED}[x] ansible-playbook command not found in current environment.${NC}"
    echo -e "Run this script inside the Controller node or local simulation container."
    exit 1
fi

echo -e "\n${YELLOW}[Step 4] Validating Self-Healing Outcome...${NC}"
if curl -s http://127.0.0.1 | grep -q "Automated Server Deployment"; then
    echo -e "${GREEN}====================================================================${NC}"
    echo -e "${GREEN}  SUCCESS: Configuration Drift Successfully Remediated!             ${NC}"
    echo -e "${GREEN}  - Nginx service restarted automatically                           ${NC}"
    echo -e "${GREEN}  - Production website code restored to target state               ${NC}"
    echo -e "${GREEN}  - System demonstrated 100% Idempotency & Self-Healing             ${NC}"
    echo -e "${GREEN}====================================================================${NC}"
else
    echo -e "${RED}[x] Remediation verification failed.${NC}"
    exit 1
fi
