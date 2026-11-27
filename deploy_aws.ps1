Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Automated Server Deployment & Monitoring - AWS Deployment" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

# 1. Check AWS CLI Authentication
Write-Host "`n[Step 1/5] Checking AWS Credentials..." -ForegroundColor Yellow
try {
    $caller = & aws sts get-caller-identity 2>&1
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: AWS credentials not configured or expired!" -ForegroundColor Red
        Write-Host "Please run 'aws configure' in your terminal and enter:" -ForegroundColor Red
        Write-Host "  - AWS Access Key ID" -ForegroundColor Red
        Write-Host "  - AWS Secret Access Key" -ForegroundColor Red
        Write-Host "  - Default region (e.g. us-east-1)" -ForegroundColor Red
        exit 1
    }
    Write-Host "AWS Authentication verified successfully!" -ForegroundColor Green
} catch {
    Write-Host "AWS CLI error: $_" -ForegroundColor Red
    exit 1
}

# 2. Check/Generate SSH Key Pair
Write-Host "`n[Step 2/5] Checking SSH Key Pair..." -ForegroundColor Yellow
$sshDir = Join-Path $HOME ".ssh"
$privateKeyPath = Join-Path $sshDir "id_rsa"
$publicKeyPath = Join-Path $sshDir "id_rsa.pub"

if (-not (Test-Path $publicKeyPath)) {
    Write-Host "SSH key not found at $publicKeyPath. Generating new 2048-bit RSA key pair..." -ForegroundColor Yellow
    if (-not (Test-Path $sshDir)) { New-Item -ItemType Directory -Path $sshDir -Force | Out-Null }
    & ssh-keygen -t rsa -b 2048 -f $privateKeyPath -N "" -C "gautam-devops-key"
    Write-Host "SSH Key pair generated at $privateKeyPath" -ForegroundColor Green
} else {
    Write-Host "SSH Public Key found at $publicKeyPath" -ForegroundColor Green
}

# 3. Terraform Provisioning
Write-Host "`n[Step 3/5] Initializing and Applying Terraform..." -ForegroundColor Yellow
$tfDir = Join-Path $PSScriptRoot "terraform"
Set-Location $tfDir

terraform init
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Terraform init failed!" -ForegroundColor Red
    exit 1
}

Write-Host "`nProvisioning AWS Infrastructure (VPC, Subnet, EC2 instances)..." -ForegroundColor Yellow
terraform apply -auto-approve
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Terraform apply failed!" -ForegroundColor Red
    exit 1
}

$controllerIp = (terraform output -raw controller_public_ip 2>$null).Trim()
$webserverIp = (terraform output -raw webserver_public_ip 2>$null).Trim()

Write-Host "`nInfrastructure provisioned successfully!" -ForegroundColor Green
Write-Host "  - Controller Public IP: $controllerIp" -ForegroundColor Cyan
Write-Host "  - Web Server Public IP: $webserverIp" -ForegroundColor Cyan

# 4. Wait for EC2 Instances to initialize SSH
Write-Host "`n[Step 4/5] Waiting 45 seconds for EC2 instances to boot and initialize SSH..." -ForegroundColor Yellow
Start-Sleep -Seconds 45

# 5. Deploy with Ansible
Write-Host "`n[Step 5/5] Deploying Configuration via Ansible..." -ForegroundColor Yellow
Write-Host "Copying Ansible files and SSH key to Controller EC2..." -ForegroundColor Yellow

$ansibleDir = Join-Path $PSScriptRoot "ansible"
$nagiosDir = Join-Path $PSScriptRoot "nagios"

# Copy private key to controller
& scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i $privateKeyPath $privateKeyPath "ubuntu@${controllerIp}:~/.ssh/id_rsa"
# Copy ansible and nagios folders to controller
& scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -r -i $privateKeyPath $ansibleDir "ubuntu@${controllerIp}:~/"
& scp -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -r -i $privateKeyPath $nagiosDir "ubuntu@${controllerIp}:~/"

Write-Host "Executing Ansible Playbook on Controller node..." -ForegroundColor Yellow
& ssh -o StrictHostKeyChecking=no -o UserKnownHostsFile=/dev/null -i $privateKeyPath "ubuntu@${controllerIp}" "chmod 600 ~/.ssh/id_rsa && cd ~/ansible && ansible-playbook -i inventory.ini playbooks/site.yml"

Write-Host "`n==========================================================" -ForegroundColor Green
Write-Host " DEPLOYMENT COMPLETE! ACCESS YOUR LIVE SERVICES:" -ForegroundColor Green
Write-Host "==========================================================" -ForegroundColor Green
Write-Host "1. Nginx Production Website:" -ForegroundColor Cyan
Write-Host "   URL: http://$webserverIp" -ForegroundColor White
Write-Host "`n2. Nagios Core Monitoring Dashboard:" -ForegroundColor Cyan
Write-Host "   URL:      http://$controllerIp/nagios4/" -ForegroundColor White
Write-Host "   Username: nagiosadmin" -ForegroundColor White
Write-Host "   Password: devopsadmin" -ForegroundColor White
Write-Host "`n3. SSH Commands for Manual Access:" -ForegroundColor Cyan
Write-Host "   Controller: ssh -i $privateKeyPath ubuntu@$controllerIp" -ForegroundColor Gray
Write-Host "   Web Server: ssh -i $privateKeyPath ubuntu@$webserverIp" -ForegroundColor Gray
Write-Host "==========================================================" -ForegroundColor Green
