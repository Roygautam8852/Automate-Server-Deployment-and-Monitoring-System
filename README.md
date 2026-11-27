<div align="center">

# ⚡ Automated Server Deployment & Monitoring System
### *Enterprise Infrastructure as Code (IaC) & Continuous Telemetry Pipeline*

<p align="center">
  <a href="https://github.com/Roygautam8852/Automate-Server-Deployment-and-Monitoring-System">
    <img src="https://readme-typing-svg.demolab.com?font=Fira+Code&weight=600&size=22&pause=1000&color=00FF66&center=true&vCenter=true&width=800&lines=Terraform+Builds+%E2%96%B6+Ansible+Configures+%E2%96%B6+Nagios+Monitors;Multi-Node+AWS+Cloud+VPC+Orchestration;Automated+NRPE+Host+%26+Service+Telemetry;Chaos+Engineering+%26+Self-Healing+Verification" alt="Typing SVG Banner" />
  </a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Status-Production%20Ready-brightgreen?style=for-the-badge&logo=statuspage&logoColor=white" alt="Status" />
  <img src="https://img.shields.io/badge/AWS-EC2%20%7C%20VPC-FF9900?style=for-the-badge&logo=amazon-aws&logoColor=white" alt="AWS" />
  <img src="https://img.shields.io/badge/Terraform-v1.5+-844FBA?style=for-the-badge&logo=terraform&logoColor=white" alt="Terraform" />
  <img src="https://img.shields.io/badge/Ansible-Automation-EE0000?style=for-the-badge&logo=ansible&logoColor=white" alt="Ansible" />
  <img src="https://img.shields.io/badge/Nagios-Core%204.x-4D88FF?style=for-the-badge&logo=nagios&logoColor=white" alt="Nagios" />
  <img src="https://img.shields.io/badge/Nginx-Reverse%20Proxy-009639?style=for-the-badge&logo=nginx&logoColor=white" alt="Nginx" />
</p>

<p align="center">
  <a href="#-system-architecture">Architecture</a> •
  <a href="#-end-to-end-workflow-pipeline">Full Workflow</a> •
  <a href="#-repository-structure">Structure</a> •
  <a href="#-quickstart-guide">Quickstart</a> •
  <a href="#-chaos-testing--verification">Chaos Testing</a> •
  <a href="#-academic-metadata">Academic Metadata</a>
</p>

---

<img src="https://raw.githubusercontent.com/andreasbm/readme/master/assets/lines/rainbow.png" width="100%" />

</div>

## 📌 Executive Summary

> **"Terraform builds, Ansible sets up, Nagios watches."**

This project delivers a **production-grade, resilient, multi-node cloud automation and real-time observability framework**. Developed under the curriculum for **INT333 (DevOps Advanced Configuration Management)** at **Lovely Professional University (LPU)**, it bridges immutable cloud provisioning with declarative state orchestration and non-intrusive active remote monitoring.

```
+-----------------------------------------------------------------------------------+
|  [1. PROVISION]               [2. CONFIGURE]                 [3. OBSERVE & HEAL]  |
|  Terraform (AWS)   =======>   Ansible Playbooks   =======>   Nagios Core + NRPE   |
|  - Custom VPC/IGW             - Nginx Web Engine             - 7 Active Services  |
|  - Security Groups            - Dynamic NRPE Agent           - Real-time Alerting |
|  - 2x EC2 Instances           - Auto Host Discovery          - Drift Detection    |
+-----------------------------------------------------------------------------------+
```

---

## 🏗️ System Architecture

<div align="center">

```mermaid
flowchart TB
    subgraph AWS["☁️ AWS Cloud — Custom VPC (10.0.0.0/16)"]
        direction TB

        subgraph Subnet["Public Subnet (10.0.1.0/24)"]
            direction LR

            subgraph Controller["🎛️ Controller Node (Ubuntu 22.04 | t3.small)"]
                AN["Ansible Control Node<br/>Dynamic Inventory Synthesis"]
                NAG["Nagios Core 4 Engine<br/>Apache2 CGI Web Portal"]
            end

            subgraph WebNode["🌐 Production Web Node (Ubuntu 22.04 | t3.micro)"]
                NGINX["Nginx Web Server<br/>Glassmorphism UI Site"]
                NRPE["NRPE Daemon (Port 5666)<br/>Custom Memory Plugin check_mem"]
            end
        end

        IGW["Internet Gateway"] --- Subnet
    end

    %% Network & Traffic Flows
    DevOps["👨‍💻 DevOps Engineer / CI Runner"] -->|"Terraform Apply"| AWS
    AN -->|"SSH: 22 Automated Playbooks"| WebNode
    NAG -->|"HTTP: 80 Health Check"| NGINX
    NAG -->|"NRPE: 5666 Service Checks"| NRPE

    NagiosAdmin["🛡️ System Administrator"] -->|"Web Browser :80/nagios4/"| NAG
    EndUser["👥 Public Web Visitors"] -->|"Web Browser :80"| NGINX

    classDef awsBox fill:#232F3E,stroke:#FF9900,stroke-width:2px,color:#fff;
    classDef nodeBox fill:#1E293B,stroke:#38BDF8,stroke-width:2px,color:#fff;
    classDef compBox fill:#0F172A,stroke:#22C55E,stroke-width:1px,color:#fff;
    class AWS awsBox;
    class Controller,WebNode nodeBox;
    class AN,NAG,NGINX,NRPE compBox;
```

</div>

---

## 🔄 End-to-End Workflow Pipeline

The entire system operates as a seamless 5-stage automated pipeline:

<div align="center">

```mermaid
sequenceDiagram
    autonumber
    actor Admin as 👨‍💻 DevOps Admin
    participant TF as 🟣 Terraform Engine
    participant AWS as ☁️ AWS Cloud (VPC/EC2)
    participant Ans as 🔴 Ansible Engine
    participant Web as 🌐 Web Server Node
    participant Nag as 🟢 Nagios Controller Node

    Note over Admin,AWS: Stage 1: Immutable Infrastructure Provisioning
    Admin->>TF: terraform apply -auto-approve
    TF->>AWS: Create VPC, IGW, Route Tables, Security Groups
    TF->>AWS: Launch Controller (t3.small) & Web Node (t3.micro)
    AWS-->>TF: Allocation of Public/Private Elastic IPs
    TF->>TF: Synthesize ansible/inventory.ini via template

    Note over Admin,Nag: Stage 2: Declarative Configuration & Deployment
    Admin->>Ans: ansible-playbook playbooks/site.yml
    Ans->>Web: Install & Configure Nginx, Deploy Responsive Site
    Ans->>Web: Deploy NRPE Agent, Configure check_mem.sh & Allowed Hosts
    Ans->>Nag: Compile & Install Nagios Core 4 & Nagios Plugins
    Ans->>Nag: Inject Host & Service Definitions (nagios_webserver.cfg)
    Ans->>Nag: Restart Nagios & Apache2 Daemons

    Note over Web,Nag: Stage 3: Continuous Real-Time Telemetry
    loop Every 60 Seconds Active Check Cycle
        Nag->>Web: HTTP GET Request (Port 80)
        Web-->>Nag: 200 OK (Response Latency under 0.05s)
        Nag->>Web: check_nrpe -H WebServer -c check_cpu
        Web-->>Nag: CPU Load OK
        Nag->>Web: check_nrpe -H WebServer -c check_mem
        Web-->>Nag: RAM Usage: 42% (Normal)
        Nag->>Web: check_nrpe -H WebServer -c check_disk
        Web-->>Nag: Disk /: 18% used
    end

    Note over Admin,Web: Stage 4: Chaos Injection & Anomaly Detection
    Admin->>Web: Simulate Crash (systemctl stop nginx)
    Nag->>Web: HTTP Health Check
    Web-->>Nag: Connection Refused (Port 80 Down)
    Nag->>Admin: TRIGGER CRITICAL ALERT (HTTP Critical)
```

</div>

---

## 📊 Comprehensive Monitoring Matrix

Nagios Core actively queries the Web Server across 7 mission-critical health vectors:

| Check Target | Protocol / Vector | Warning Threshold | Critical Threshold | Check Plugin |
|:-------------|:-----------------:|:-----------------:|:------------------:|:-------------|
| **HTTP Web Service** | TCP :80 HTTP | Status != 200 | Port Unreachable | `check_http` |
| **SSH Daemon** | TCP :22 SSH | Latency > 2s | Connection Timeout | `check_ssh` |
| **CPU Utilization** | NRPE Daemon | Load 5.0, 4.0, 3.0 | Load 10.0, 6.0, 4.0 | `check_load` |
| **Memory (RAM) Usage** | NRPE Daemon | 80% Usage | 90% Usage | Custom `check_mem.sh` |
| **Root Disk Capacity** | NRPE Daemon | < 20% Free Space | < 10% Free Space | `check_disk` |
| **Zombie Processes** | NRPE Daemon | > 5 Zombies | > 10 Zombies | `check_zombie_procs` |
| **Total Thread Load** | NRPE Daemon | > 250 Processes | > 400 Processes | `check_total_procs` |

---

## 📁 Repository Structure

```
Automate-Server-Deployment-and-Monitoring-System/
├── .gitignore                         # Standard git excludes (keys, states, caches)
├── README.md                          # Interactive Animated Master Documentation
├── deploy_aws.ps1                     # One-click Windows PowerShell deployment runner
├── destroy_aws.ps1                    # One-click tear-down script to prevent AWS charges
│
├── terraform/                         # MODULE 1: Infrastructure as Code (AWS)
│   ├── main.tf                        # VPC, Subnet, IGW, Route Table, SGs, EC2 Instances
│   ├── variables.tf                   # Instance types, regions, key pairs, CIDR blocks
│   ├── outputs.tf                     # Public IPs, Private IPs, Access URLs, SSH strings
│   ├── terraform.tfvars.example       # Example variable overrides for easy setup
│   └── templates/
│       └── inventory.tmpl             # Dynamic template rendering ansible/inventory.ini
│
├── ansible/                           # MODULE 2: Configuration Management
│   ├── ansible.cfg                    # SSH pipelining, host key bypass, inventory defaults
│   ├── inventory.ini.example          # Sample multi-group inventory template
│   ├── playbooks/
│   │   ├── site.yml                   # Master playbook orchestrating whole infrastructure
│   │   ├── webserver.yml              # Nginx, custom website, NRPE, check_mem installation
│   │   └── nagios.yml                 # Nagios 4 compile/setup, Apache CGI, check definitions
│   ├── templates/
│   │   ├── nrpe.cfg.j2                # Jinja2 template for secure NRPE configuration
│   │   └── nagios_webserver.cfg.j2    # Jinja2 template for Nagios host & 7 service checks
│   ├── files/
│   │   └── check_mem.sh               # Custom Bash script for RAM % calculation
│   └── site/                          # Modern glassmorphism web application
│       ├── index.html                 # Responsive dashboard frontend
│       ├── style.css                  # Dark-mode styling, animations, telemetry cards
│       ├── app.js                     # Real-time clock & ping telemetry simulator
│       └── images/                    # UI assets and product thumbnails
│
├── nagios/                            # MODULE 3: Standalone Installation & Config
│   ├── install_nagios.sh              # Ubuntu Bash installer for Nagios Core 4 source
│   ├── install_nrpe.sh                # Ubuntu Bash installer for NRPE agent & plugins
│   ├── configs/                       # Reference definitions (hosts, services, commands)
│   └── plugins/
│       └── check_mem.sh               # Direct NRPE RAM check plugin
│
├── tests/                             # MODULE 4: Validation & Chaos Engineering
│   ├── verify_services.py             # Python matrix verifying all ports & HTTP endpoints
│   ├── test_failures.sh               # Chaos simulator (stops Nginx, creates CPU/RAM load)
│   └── test_drift.sh                  # Configuration drift & Ansible idempotency tester
│
└── docs/                              # MODULE 5: Technical Documentation
    ├── ARCHITECTURE.md                # Network topology, security boundaries, protocols
    ├── RUNBOOK.md                     # Step-by-step zero-to-hero operational guide
    └── PRESENTATION_NOTES.md          # Comprehensive Viva evaluation Q&A guide
```

---

## 🚀 Quickstart Guide

### Option 1: Automated 1-Click AWS Deployment (PowerShell)

Run the included automated orchestrator:
```powershell
.\deploy_aws.ps1
```
*The script automatically provisions AWS infrastructure via Terraform, generates the dynamic inventory, waits for SSH availability, and triggers the full Ansible configuration playbook.*

---

### Option 2: Step-by-Step Manual Deployment

#### 1️⃣ Provision Cloud Infrastructure (Terraform)
```bash
cd terraform
cp terraform.tfvars.example terraform.tfvars
# Update your AWS key pair name and SSH path in terraform.tfvars

terraform init
terraform plan
terraform apply -auto-approve
```
*Terraform outputs all public IPs and dynamically writes `ansible/inventory.ini`.*

#### 2️⃣ Orchestrate Nodes & Monitoring (Ansible)
```bash
cd ../ansible

# Test connectivity to both nodes
ansible -i inventory.ini all -m ping

# Run master configuration playbook
ansible-playbook -i inventory.ini playbooks/site.yml
```

#### 3️⃣ Access Live Environments
- 🌐 **Web Server Frontend:** `http://<webserver_public_ip>/`
- 🛡️ **Nagios Monitoring Dashboard:** `http://<controller_public_ip>/nagios4/`
  - **Username:** `nagiosadmin`
  - **Password:** `devopsadmin` (configurable in Ansible)

---

## 🧪 Chaos Testing & Self-Healing Verification

<details>
<summary><b>🔥 Click to view Chaos & Failure Testing Scenarios</b></summary>
<br>

### 1. Automated Health Check Matrix
Run the comprehensive Python verification script:
```bash
python3 tests/verify_services.py --web-host <webserver_ip> --controller-host <controller_ip>
```

### 2. Service Outage Simulation (Nginx Down)
```bash
# Force kill Nginx on webserver to verify Nagios critical alert
bash tests/test_failures.sh --stop-nginx

# Refresh Nagios Web UI -> Service status turns CRITICAL (Red)

# Restore service to normal state
bash tests/test_failures.sh --start-nginx

# Nagios auto-recovers to OK (Green)
```

### 3. Configuration Drift & Idempotency Testing
```bash
# Artificially alter web server configuration files
bash tests/test_drift.sh

# Re-run Ansible to verify self-healing desired state enforcement
ansible-playbook -i ansible/inventory.ini ansible/playbooks/webserver.yml
```

</details>

---

## 🧹 Infrastructure Teardown

To avoid incurring any unwanted AWS cloud charges when you are done testing:

```powershell
.\destroy_aws.ps1
```
*Or manually:*
```bash
cd terraform
terraform destroy -auto-approve
```

---

## 🎓 Academic Metadata

<div align="center">

| Attribute | Details |
|:---|:---|
| **Student Name** | **Gautam Kumar** |
| **Registration Number** | **12307749** |
| **Roll Number / Section** | **K302315** |
| **Degree Program** | **B.Tech. Computer Science & Engineering** |
| **Course Code & Title** | **INT333 — DevOps Advanced Configuration Management** |
| **Institution** | **Lovely Professional University (LPU), Punjab, India** |
| **Faculty Mentor / Guide** | **Asst. Prof. Rakesh Gagneja** (School of Computer Science & Engineering) |

</div>

---

<div align="center">

Made with ❤️ by [Gautam Kumar](https://github.com/Roygautam8852) • INT333 DevOps Project

⭐ **Star this repository if you find it helpful!** ⭐

</div>
