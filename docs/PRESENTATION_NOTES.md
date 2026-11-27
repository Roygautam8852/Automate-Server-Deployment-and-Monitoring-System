# Academic Project Presentation & Viva Q&A Guide

**Project Title:** Automated Server Deployment and Monitoring System  
**Student Name:** Gautam Kumar | **Reg. No.:** 12307749  
**Course:** INT333 (DevOps Advanced Configuration Management)  
**Supervisor:** Asst. Prof. Rakesh Gagneja | School of Computer Science & Engineering, LPU  

---

## 1. Executive Summary in 30 Seconds

> "Respected Professor, my project addresses the core challenge of manual server management: human errors, configuration drift, and late outage detection.  
> We implemented the DevOps paradigm: **'Terraform builds, Ansible sets up, and Nagios watches.'**  
> Using Terraform, we provision a VPC and two AWS EC2 instances (a Controller node and a Web node) with strictly segregated security groups. Ansible automatically configures Nginx, deploys our static website, and configures the Nagios Remote Plugin Executor (NRPE). Finally, Nagios Core continuously monitors host health, HTTP availability, CPU, disk, and memory. When configuration drift or failure occurs, re-running Ansible restores the exact desired state."

---

## 2. Key Viva / Evaluation Questions & Best Answers

### Q1: Why use Terraform for provisioning and Ansible for configuration instead of doing everything with just one tool?
**Answer:**
- **Terraform** is declarative and excels at **orchestrating cloud infrastructure lifecycle** (creating VPCs, subnets, internet gateways, security groups, and spinning up VMs). It tracks real-world cloud state in a statefile (`terraform.tfstate`).
- **Ansible** excels at **in-guest OS configuration management and software deployment** (installing packages, templating config files, restarting daemons).
- Combining both provides **separation of concerns**: Terraform manages the cloud lifecycle, while Ansible manages the host operating system state without cloud-vendor lock-in.

### Q2: What is Configuration Drift, and how does your project handle it?
**Answer:**
- Configuration drift happens when servers gradually deviate from their known baseline due to manual hotfixes, unrecorded tweaks, or rogue edits.
- Ansible is inherently **idempotent**: running a playbook multiple times produces the same desired target state.
- In our Module 4 test (`test_drift.sh`), we deface `/var/www/html/index.html` and stop Nginx. When we re-run `ansible-playbook`, Ansible detects the difference, restores the exact target files, restarts the service, and brings the server back into compliance automatically.

### Q3: How does Nagios monitor internal metrics like Memory and CPU on a remote EC2 instance?
**Answer:**
- Standard network checks like PING and HTTP only query external ports.
- For internal metrics (CPU load, RAM percentage, disk space), we deploy **NRPE (Nagios Remote Plugin Executor)** on port `5666` of the Web Server.
- When Nagios Core on the Controller wants to check CPU or RAM, it contacts the NRPE daemon using `check_nrpe`. NRPE runs the local check script (`check_load`, `check_disk`, or our custom `check_mem.sh`) on the target instance and returns the exit status code (0 = OK, 1 = WARNING, 2 = CRITICAL) and performance metrics back to Nagios.

### Q4: Why did you write a custom `check_mem.sh` script?
**Answer:**
- Standard Linux `nagios-plugins` packages provide `check_disk`, `check_users`, and `check_load`, but do not ship with an active memory percentage check script for modern Linux kernels.
- We developed `check_mem.sh` to parse `/proc/meminfo`, calculate used memory accounting for buffers and cache, and return formatted performance data with configurable warning (-w) and critical (-c) thresholds.

### Q5: How is security maintained between the Controller and the Web Server?
**Answer:**
- Security groups in AWS act as stateful firewalls.
- The Web Server security group **restricts port 22 (SSH) and port 5666 (NRPE)** to only accept connections originating from the Controller Security Group ID.
- Only port 80 (HTTP) is opened to the public internet for web visitors. The monitoring and deployment channels remain completely isolated.

### Q6: What are the primary limitations of the project and proposed future enhancements?
**Answer:**
- **Limitations:** Currently deployed on two single EC2 instances without multi-region redundancy or an Application Load Balancer.
- **Future Enhancements:**
  1. Adding AWS ALB with Auto Scaling Groups.
  2. Integrating Nagios with AWS SNS / Slack webhook for instant SMS/mobile alerting.
  3. Adding a Jenkins CI/CD pipeline triggered by Git commits.
