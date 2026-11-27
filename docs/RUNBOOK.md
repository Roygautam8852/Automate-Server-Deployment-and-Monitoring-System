# Execution Runbook: Step-by-Step Deployment & Testing

**Project:** Automated Server Deployment and Monitoring System  
**Student:** Gautam Kumar (Reg: 12307749)  
**Course:** INT333 DevOps Advanced Configuration Management  

---

## Prerequisites Checklist

1. **AWS CLI** installed and configured (`aws configure` with AWS Access Key, Secret Key, and default region `us-east-1`).
2. **Terraform CLI** installed (`>= 1.3.0`).
3. **SSH Key Pair** generated locally (`ssh-keygen -t rsa -b 2048 -f ~/.ssh/id_rsa`).
4. **Ansible CLI** (or running inside the controller node / Docker simulation).

---

## Phase 1: Infrastructure Provisioning (Terraform)

```bash
# 1. Navigate to terraform directory
cd terraform

# 2. Review and configure variables
cp terraform.tfvars.example terraform.tfvars
# (Optionally update public_key_path and admin_ip_cidr in terraform.tfvars)

# 3. Initialize Terraform providers
terraform init

# 4. Preview execution plan
terraform plan

# 5. Apply and provision AWS resources
terraform apply -auto-approve
```

**Expected Outputs:**
- `controller_public_ip`
- `webserver_public_ip`
- `website_url` (`http://<webserver_public_ip>`)
- `nagios_web_url` (`http://<controller_public_ip>/nagios4/`)
- Dynamic inventory file generated at `ansible/inventory.ini`!

---

## Phase 2: Configuration & Deployment (Ansible)

```bash
# 1. Navigate to ansible directory
cd ../ansible

# 2. Test SSH connectivity to both hosts
ansible -i inventory.ini all -m ping

# 3. Execute master playbook (runs Web Server setup + Nagios Controller setup)
ansible-playbook -i inventory.ini playbooks/site.yml
```

**What Happens Automatically:**
1. Connects to `web_node`:
   - Installs Nginx.
   - Copies custom HTML5/CSS3 site into `/var/www/html/`.
   - Installs Nagios NRPE server & custom memory monitoring script (`check_mem.sh`).
   - Starts and enables Nginx and NRPE services.
2. Connects to `controller_node`:
   - Installs Nagios Core 4, Apache2, and NRPE check plugins.
   - Configures Apache CGI & htpasswd credentials (`nagiosadmin` / `devopsadmin`).
   - Deploys `webserver.cfg` targeting the Web Server IP.
   - Verifies configuration syntax and restarts Nagios.

---

## Phase 3: Accessing the Live Services

1. **Nginx Production Website:**
   - Open browser at: `http://<webserver_public_ip>`
   - Verify the custom INT333 deployment status page loads with green status badges and server telemetry.

2. **Nagios Core Web Interface:**
   - Open browser at: `http://<controller_public_ip>/nagios4/`
   - Log in with:
     - **Username:** `nagiosadmin`
     - **Password:** `devopsadmin` (or customized password)
   - Click **"Hosts"** or **"Services"** on the left navigation bar.
   - Verify all 7 checks (PING, SSH, HTTP, CPU Load, Disk, Memory, Nginx) show **OK (Green)**.

---

## Phase 4: Failure Testing & Self-Healing Verification (Module 4)

### Test A: Web Service Outage & Nagios Detection
```bash
# SSH into webserver
ssh -i ~/.ssh/id_rsa ubuntu@<webserver_public_ip>

# Stop Nginx web service
sudo systemctl stop nginx

# In Nagios dashboard:
# Observe "HTTP Port 80 Nginx Website" change to CRITICAL (Red) within 60 seconds!

# Restart Nginx
sudo systemctl start nginx

# Observe Nagios status return to OK (Green).
```

### Test B: Configuration Drift & Self-Healing (Idempotency)
```bash
# 1. Corrupt the website content manually
ssh -i ~/.ssh/id_rsa ubuntu@<webserver_public_ip>
echo "<h1>Unauthorized Drift</h1>" | sudo tee /var/www/html/index.html

# 2. Re-run Ansible playbook from local / controller machine
cd ansible
ansible-playbook -i inventory.ini playbooks/webserver.yml

# 3. Inspect website again
curl http://<webserver_public_ip>
# The original Gautam Kumar INT333 site is 100% restored!
```

---

## Phase 5: Resource Teardown (Clean Up AWS Cost)

```bash
cd terraform
terraform destroy -auto-approve
```
