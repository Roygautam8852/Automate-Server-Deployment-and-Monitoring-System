#!/usr/bin/env python3
"""
Automated Service Verification & Health Check Script
Author: Gautam Kumar (Reg: 12307749)
Course: INT333 DevOps Advanced Configuration Management
"""

import sys
import socket
import urllib.request
import urllib.error
import argparse
import time

GREEN = "\033[92m"
RED = "\033[91m"
YELLOW = "\033[93m"
CYAN = "\033[96m"
BOLD = "\033[1m"
RESET = "\033[0m"


def check_tcp_port(host: str, port: int, timeout: float = 3.0) -> bool:
    try:
        with socket.create_connection((host, port), timeout=timeout):
            return True
    except (socket.timeout, ConnectionRefusedError, OSError):
        return False


def check_http_endpoint(url: str, timeout: float = 5.0) -> tuple[int, str]:
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "DevOps-Health-Checker/1.0"})
        with urllib.request.urlopen(req, timeout=timeout) as resp:
            content = resp.read().decode("utf-8", errors="ignore")
            return resp.status, content
    except urllib.error.HTTPError as e:
        return e.code, str(e.reason)
    except Exception as e:
        return 0, str(e)


def main():
    parser = argparse.ArgumentParser(description="Verify Deployment Health for INT333 Project")
    parser.add_argument("--web-host", default="127.0.0.1", help="Public/Private IP of Web Server")
    parser.add_argument("--controller-host", default="127.0.0.1", help="Public/Private IP of Controller")
    args = parser.parse_args()

    print(f"\n{BOLD}{CYAN}====================================================================")
    print("  DEV-OPS DEPLOYMENT VERIFICATION MATRIX")
    print(f"  Project : Automated Server Deployment and Monitoring System")
    print(f"  Student : Gautam Kumar (Reg: 12307749) | INT333")
    print(f"===================================================================={RESET}\n")

    results = []

    # Check 1: Web Server Port 80 (HTTP)
    port_80 = check_tcp_port(args.web_host, 80)
    results.append(("Web Server Port 80 (TCP)", "PASS" if port_80 else "FAIL", port_80))

    # Check 2: Web Server HTTP Content
    http_code, content = check_http_endpoint(f"http://{args.web_host}")
    is_valid_html = (http_code == 200 and "Automated Server Deployment" in content)
    results.append(("Nginx HTML/CSS Website Served (HTTP 200)", "PASS" if is_valid_html else f"FAIL (HTTP {http_code})", is_valid_html))

    # Check 3: Web Server Port 22 (SSH)
    port_22 = check_tcp_port(args.web_host, 22)
    results.append(("Web Server Port 22 (SSH for Ansible)", "PASS" if port_22 else "FAIL", port_22))

    # Check 4: NRPE Daemon Port 5666
    port_5666 = check_tcp_port(args.web_host, 5666)
    results.append(("Web Server Port 5666 (NRPE Daemon)", "PASS" if port_5666 else "FAIL", port_5666))

    # Check 5: Controller Port 80 (Nagios Web Dashboard)
    controller_port_80 = check_tcp_port(args.controller_host, 80)
    results.append(("Controller Port 80 (Nagios Apache Web)", "PASS" if controller_port_80 else "FAIL", controller_port_80))

    # Check 6: Nagios Web Auth / Endpoint
    nagios_code, _ = check_http_endpoint(f"http://{args.controller_host}/nagios4/")
    nagios_ok = nagios_code in (200, 401) # 401 indicates htpasswd auth active!
    status_str = f"PASS (Auth Protected: {nagios_code})" if nagios_ok else f"FAIL ({nagios_code})"
    results.append(("Nagios Core Dashboard Accessible", status_str, nagios_ok))

    # Summary Display
    print(f"{BOLD}{'Service Component':<45} | {'Status':<25}{RESET}")
    print("-" * 72)
    passed_count = 0
    for name, status, passed in results:
        color = GREEN if passed else RED
        status_display = f"{color}{status}{RESET}"
        print(f"{name:<45} | {status_display:<25}")
        if passed:
            passed_count += 1

    print("-" * 72)
    print(f"Total Checks: {len(results)} | Passed: {passed_count} | Failed: {len(results) - passed_count}\n")

    if passed_count == len(results):
        print(f"{GREEN}{BOLD}[✓] ALL SYSTEM COMPONENTS ARE HEALTHY AND RUNNING AS SPECIFIED!{RESET}\n")
        sys.exit(0)
    else:
        print(f"{YELLOW}[!] Some services did not respond. Check firewall/security groups.{RESET}\n")
        sys.exit(1)


if __name__ == "__main__":
    main()
