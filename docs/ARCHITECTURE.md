# System Architecture Documentation

**Project Title:** Automated Server Deployment and Monitoring System  
**Course Code:** INT333 (DevOps Advanced Configuration Management)  
**Student Name:** Gautam Kumar | **Registration No.:** 12307749 | **Section:** K302315  
**Supervisor:** Asst. Prof. Rakesh Gagneja | Lovely Professional University  

---

## 1. High-Level Design Principle

> **"Terraform builds, Ansible sets up, Nagios watches."**

```
+-----------------------------------------------------------------------------------+
|                               AWS Cloud (VPC: 10.0.0.0/16)                        |
|                                                                                   |
|  +--------------------------------+             +-------------------------------+ |
|  | Instance 1: Controller Server  |             |  Instance 2: Web Server       | |
|  | Ubuntu 22.04 LTS (t3.small)    |             |  Ubuntu 22.04 LTS (t2.micro)  | |
|  |                                |   SSH:22    |                               | |
|  |   [Ansible Controller]         | ----------->|   [Nginx Engine]              | |
|  |   • Playbooks & Inventory      |  (Deploy)   |   • HTML/CSS/JS Website       | |
|  |   • Idempotent Configuration   |             |   • Port 80 Open to Public    | |
|  |                                |             |                               | |
|  |   [Nagios Core 4]              |             |   [NRPE Daemon (Port 5666)]   | |
|  |   • HTTP / SSH Checks          | ----------->|   • check_load  (CPU)         | |
|  |   • NRPE Remote Plugin Client  | HTTP:80/5666|   • check_disk  (Storage)     | |
|  |   • Web UI (Apache2)           |  (Monitor)  |   • check_mem   (RAM)         | |
|  +--------------------------------+             +-------------------------------+ |
|                 |                                               |                 |
+-----------------|-----------------------------------------------|-----------------+
                  |                                               |
                  v                                               v
        [Admin Web Browser]                             [End-User Web Visitors]
      Nagios Dashboard (:80/nagios4)                      Website Root (:80)
```

---

## 2. Infrastructure Flow Stages

| Stage | Tool | Role & Responsibility |
|---|---|---|
| **1. Provision** | **Terraform** | Creates AWS VPC, Internet Gateway, Subnet, Route Table, Security Groups, EC2 Key Pair, and provisions both Controller & WebServer instances. Automatically renders `ansible/inventory.ini`. |
| **2. Configure** | **Ansible** | Connects via SSH to Web Server, installs Nginx, copies website files, deploys `nagios-nrpe-server`, installs custom plugins (`check_mem.sh`), and configures firewall rules. Also provisions Nagios Core on the Controller. |
| **3. Monitor** | **Nagios Core** | Performs active polling every 60 seconds against the Web Server: verifying HTTP 200, SSH port 22 responsiveness, and executing remote NRPE queries (CPU load, memory consumption, disk capacity). |
| **4. Self-Heal** | **Ansible** | Restores state if configuration drift or manual tampering occurs (Idempotency). |

---

## 3. Security Groups Matrix

### A. Controller Security Group (`controller-sg`)
| Traffic | Port | Protocol | Source / Destination | Purpose |
|---|---|---|---|---|
| Inbound | `22` | TCP | Admin CIDR (`admin_ip_cidr`) | SSH Administrative Access |
| Inbound | `80` | TCP | Admin CIDR (`admin_ip_cidr`) | Nagios Core Web GUI (`/nagios4/`) |
| Outbound | All | Any | `0.0.0.0/0` | Outbound package updates & SSH |

### B. Web Server Security Group (`web-sg`)
| Traffic | Port | Protocol | Source / Destination | Purpose |
|---|---|---|---|---|
| Inbound | `80` | TCP | `0.0.0.0/0` (Public) | Production website access |
| Inbound | `22` | TCP | Controller SG ID | Ansible deployment & automation |
| Inbound | `5666` | TCP | Controller SG ID | Nagios Remote Plugin Executor (NRPE) |
| Inbound | `ICMP` | Ping | Controller SG ID | Nagios Ping reachability check |
| Outbound | All | Any | `0.0.0.0/0` | Software package installation |

---

## 4. Nagios Active Checks Specification

1. **`PING`**: Verifies latency (< 100ms) and packet loss (< 20%).
2. **`check_http`**: Sends HTTP GET to Web Server port 80; alerts if response != 200 OK.
3. **`check_ssh`**: Probes port 22 banner exchange; alerts on connection refusal.
4. **`check_nrpe!check_load`**: Evaluates 1m, 5m, 15m CPU load (Warning: >0.15, Critical: >0.30 per core).
5. **`check_nrpe!check_disk`**: Monitors root `/` partition free capacity (Warning: < 20%, Critical: < 10%).
6. **`check_nrpe!check_mem`**: Evaluates active RAM usage via custom `check_mem.sh` (Warning: > 80%, Critical: > 90%).
7. **`check_nrpe!check_nginx`**: Checks whether `nginx` process daemon is active.
