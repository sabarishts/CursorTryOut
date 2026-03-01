# Run this script after installing Git: https://git-scm.com/download/win
# Usage: .\push-to-git.ps1
# Or with your repo URL: .\push-to-git.ps1 -RemoteUrl "https://github.com/YOUR_USERNAME/YOUR_REPO.git"

param(
    [string]$RemoteUrl = ""
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

# Find git
$git = $null
if (Get-Command git -ErrorAction SilentlyContinue) { $git = "git" }
elseif (Test-Path "C:\Program Files\Git\bin\git.exe") { $git = "C:\Program Files\Git\bin\git.exe" }
elseif (Test-Path "C:\Program Files (x86)\Git\bin\git.exe") { $git = "C:\Program Files (x86)\Git\bin\git.exe" }

if (-not $git) {
    Write-Host "Git not found. Install from https://git-scm.com/download/win and add to PATH." -ForegroundColor Red
    exit 1
}

# Init and first commit
if (-not (Test-Path ".git")) {
    & $git init
    & $git add .
    & $git commit -m "Initial commit"
    Write-Host "Created initial commit." -ForegroundColor Green
} else {
    $status = & $git status --porcelain
    if ($status) {
        & $git add .
        & $git commit -m "Update project"
        Write-Host "Committed changes." -ForegroundColor Green
    }
}

# Remote and push
if ($RemoteUrl) {
    $exists = & $git remote 2>$null
    if ($exists -notmatch "origin") { & $git remote add origin $RemoteUrl }
    & $git branch -M main
    & $git push -u origin main
    Write-Host "Pushed to origin main." -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "Repo is ready. To push to GitHub/GitLab:" -ForegroundColor Yellow
    Write-Host "  1. Create a new repo on GitHub (or your host), then run:"
    Write-Host '  git remote add origin https://github.com/YOUR_USERNAME/YOUR_REPO.git'
    Write-Host "  git branch -M main"
    Write-Host "  git push -u origin main"
    Write-Host ""
}
