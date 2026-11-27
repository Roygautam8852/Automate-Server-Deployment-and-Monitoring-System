#!/usr/bin/env bash
# ==============================================================================
# Script: test_failures.sh
# Module 4: Failure Testing and Detection Verification
# Author: Gautam Kumar (Reg: 12307749) - INT333 Project
# ==============================================================================

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo -e "${BLUE}====================================================================${NC}"
echo -e "${BLUE}  DevOps Failure Simulation & Nagios Detection Test Suite            ${NC}"
echo -e "${BLUE}  Author: Gautam Kumar | Reg: 12307749 | INT333                      ${NC}"
echo -e "${BLUE}====================================================================${NC}"

usage() {
    echo "Usage: $0 [option]"
    echo "  --stop-nginx     : Stop Nginx to simulate web outage"
    echo "  --start-nginx    : Restore Nginx service"
    echo "  --stress-cpu     : Simulate high CPU spike for 45s"
    echo "  --stress-mem     : Simulate memory pressure"
    echo "  --tamper-site    : Modify website to induce configuration drift"
    echo "  --restore-all    : Run Ansible to heal the environment"
    exit 1
}

MODE=${1:-"--help"}

case "$MODE" in
    --stop-nginx)
        echo -e "${YELLOW}[!] Simulating Failure: Stopping Nginx web service...${NC}"
        sudo systemctl stop nginx
        echo -e "${RED}[x] Nginx stopped! Check Nagios dashboard in 60s for CRITICAL state on Port 80.${NC}"
        ;;

    --start-nginx)
        echo -e "${GREEN}[+] Restoring Nginx service...${NC}"
        sudo systemctl start nginx
        echo -e "${GREEN}[✓] Nginx started! Nagios will return to OK (GREEN).${NC}"
        ;;

    --stress-cpu)
        echo -e "${YELLOW}[!] Simulating Failure: Spawning high CPU load for 40 seconds...${NC}"
        if command -v stress-ng &> /dev/null; then
            stress-ng --cpu 2 --timeout 40s --metrics-brief
        else
            echo "Running CPU stress loop in background for 35s..."
            (for i in 1 2; do while :; do :; done & done; sleep 35; kill $(jobs -p)) || true
        fi
        echo -e "${RED}[x] CPU spike completed! Observe Nagios 'CPU Load' alert.${NC}"
        ;;

    --stress-mem)
        echo -e "${YELLOW}[!] Simulating Failure: Allocating heavy memory chunk...${NC}"
        python3 -c 'a = bytearray(1024 * 1024 * 500); import time; time.sleep(30)' 2>/dev/null || true
        echo -e "${RED}[x] Memory allocation released.${NC}"
        ;;

    --tamper-site)
        echo -e "${YELLOW}[!] Inducing Configuration Drift: Tampering /var/www/html/index.html...${NC}"
        echo "<h1>DEFACED / ACCIDENTALLY DELETED CONTENT</h1>" | sudo tee /var/www/html/index.html > /dev/null
        echo -e "${RED}[x] File tampered! Test Ansible drift remediation with ./test_drift.sh${NC}"
        ;;

    --restore-all)
        echo -e "${GREEN}[+] Triggering Ansible remediation playbook...${NC}"
        cd "$(dirname "$0")/../ansible"
        ansible-playbook -i inventory.ini playbooks/webserver.yml
        echo -e "${GREEN}[✓] All services and configurations restored to desired state!${NC}"
        ;;

    *)
        usage
        ;;
esac
