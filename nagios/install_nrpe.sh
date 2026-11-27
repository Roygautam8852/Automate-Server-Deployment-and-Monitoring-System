#!/usr/bin/env bash
# ==============================================================================
# Script: install_nrpe.sh
# Purpose: Direct bash installation of Nagios NRPE Agent on Web Server
# Author: Gautam Kumar (Reg: 12307749) - INT333 Project
# Usage: ./install_nrpe.sh <CONTROLLER_IP>
# ==============================================================================

set -e

CONTROLLER_IP=${1:-"127.0.0.1"}

echo "=== [1/4] Installing NRPE Server and Nagios Plugins ==="
sudo apt-get update -y
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nagios-nrpe-server \
    nagios-plugins \
    nagios-plugins-basic \
    nagios-plugins-standard

echo "=== [2/4] Deploying custom memory check script ==="
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
if [ -f "$SCRIPT_DIR/plugins/check_mem.sh" ]; then
    sudo cp "$SCRIPT_DIR/plugins/check_mem.sh" /usr/lib/nagios/plugins/check_mem.sh
else
    # Fallback inline creation
    sudo tee /usr/lib/nagios/plugins/check_mem.sh > /dev/null << 'EOF'
#!/usr/bin/env bash
TOTAL=$(awk '/MemTotal:/ {print $2}' /proc/meminfo)
FREE=$(awk '/MemFree:/ {print $2}' /proc/meminfo)
BUFFERS=$(awk '/Buffers:/ {print $2}' /proc/meminfo)
CACHED=$(awk '/^Cached:/ {print $2}' /proc/meminfo)
USED=$(( TOTAL - FREE - BUFFERS - CACHED ))
PERCENT=$(( (USED * 100) / TOTAL ))
if [ "$PERCENT" -ge 90 ]; then
    echo "CRITICAL - Memory at ${PERCENT}%"; exit 2
elif [ "$PERCENT" -ge 80 ]; then
    echo "WARNING - Memory at ${PERCENT}%"; exit 1
else
    echo "OK - Memory at ${PERCENT}%"; exit 0
fi
EOF
fi
sudo chmod +x /usr/lib/nagios/plugins/check_mem.sh

echo "=== [3/4] Configuring /etc/nagios/nrpe.cfg for Controller ($CONTROLLER_IP) ==="
sudo sed -i "s/^allowed_hosts=.*/allowed_hosts=127.0.0.1,::1,$CONTROLLER_IP/" /etc/nagios/nrpe.cfg

# Add custom commands if not already present
if ! grep -q "check_mem" /etc/nagios/nrpe.cfg; then
    sudo tee -a /etc/nagios/nrpe.cfg > /dev/null << 'EOF'
command[check_mem]=/usr/lib/nagios/plugins/check_mem.sh -w 80 -c 90
command[check_disk]=/usr/lib/nagios/plugins/check_disk -w 20% -c 10% -p /
command[check_load]=/usr/lib/nagios/plugins/check_load -r -w .15,.10,.05 -c .30,.25,.20
command[check_nginx]=/usr/lib/nagios/plugins/check_procs -c 1: -C nginx
EOF
fi

echo "=== [4/4] Restarting NRPE daemon ==="
sudo systemctl enable nagios-nrpe-server
sudo systemctl restart nagios-nrpe-server

echo "===================================================================="
echo "Nagios NRPE Agent Installed and listening on Port 5666!"
echo "Allowed Controller: $CONTROLLER_IP"
echo "===================================================================="
