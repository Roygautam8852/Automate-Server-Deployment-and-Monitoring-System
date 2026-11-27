Write-Host "==========================================================" -ForegroundColor Red
Write-Host " DESTROYING AWS INFRASTRUCTURE TO PREVENT CHARGES" -ForegroundColor Red
Write-Host "==========================================================" -ForegroundColor Red

$tfDir = Join-Path $PSScriptRoot "terraform"
Set-Location $tfDir

terraform destroy -auto-approve

if ($LASTEXITCODE -eq 0) {
    Write-Host "`nAll AWS resources terminated cleanly! No further charges." -ForegroundColor Green
} else {
    Write-Host "`nTerraform destroy encountered an issue. Please check the logs above." -ForegroundColor Yellow
}
