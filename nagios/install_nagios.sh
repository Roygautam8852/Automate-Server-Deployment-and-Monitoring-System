#!/usr/bin/env bash
# ==============================================================================
# Script: install_nagios.sh
# Purpose: Direct bash installation of Nagios Core 4 & Apache on Ubuntu 22.04
# Author: Gautam Kumar (Reg: 12307749) - INT333 Project
# ==============================================================================

set -e

echo "=== [1/5] Updating system packages ==="
sudo apt-get update -y

echo "=== [2/5] Installing Nagios Core, Apache, and NRPE check plugin ==="
sudo DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nagios4 \
    nagios4-cgi \
    nagios4-common \
    nagios-plugins \
    nagios-plugins-basic \
    nagios-plugins-standard \
    nagios-nrpe-plugin \
    apache2 \
    apache2-utils \
    curl

echo "=== [3/5] Enabling Apache modules ==="
sudo a2enmod cgi rewrite
sudo systemctl restart apache2

echo "=== [4/5] Setting up admin credentials (default: nagiosadmin / devopsadmin) ==="
sudo htpasswd -b -c /etc/nagios4/htpasswd.users nagiosadmin devopsadmin

echo "=== [5/5] Verifying Nagios configuration & starting service ==="
sudo nagios4 -v /etc/nagios4/nagios.cfg
sudo systemctl enable nagios4 apache2
sudo systemctl restart nagios4

echo "===================================================================="
echo "Nagios Core Installation Complete!"
echo "Access Nagios Web Dashboard at: http://<CONTROLLER_IP>/nagios4/"
echo "Username: nagiosadmin"
echo "Password: devopsadmin"
echo "===================================================================="
