# Starts the FreshLife backend (127.0.0.1 + laptop hotspot, via .venv) and the Angular web app,
# each in its own PowerShell window. Run from anywhere:
#   powershell -ExecutionPolicy Bypass -File .\scripts\Start-Dev.ps1
[CmdletBinding()]
param([switch]$NoWeb)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python)) { throw 'Create the project Python environment first; see README.md.' }
$shell = (Get-Process -Id $PID).Path

# Export public client config (apps/mobile/.env, web config, Angular proxy).
& $python (Join-Path $PSScriptRoot 'export_client_config.py')
if ($LASTEXITCODE -ne 0) { throw 'Could not export client configuration.' }

# Backend: turns on the Windows hotspot, then serves on 127.0.0.1 and the hotspot IP (port from .env).
$backend = Join-Path $PSScriptRoot 'Start-HotspotBackend.ps1'
Start-Process -FilePath $shell -WorkingDirectory $projectRoot -ArgumentList @(
    '-NoExit', '-ExecutionPolicy', 'Bypass', '-File', $backend
)

if (-not $NoWeb) {
    $web = Join-Path $projectRoot 'apps\web'
    $webCommand = "Set-Location -LiteralPath '$web'; " +
        "if (-not (Test-Path 'node_modules')) { npm install }; npm start"
    Start-Process -FilePath $shell -WorkingDirectory $web -ArgumentList @(
        '-NoExit', '-ExecutionPolicy', 'Bypass', '-Command', $webCommand
    )
}

Write-Output 'Started in separate windows:'
Write-Output '  Backend (PC):    http://127.0.0.1:8000/docs'
Write-Output '  Backend (phone): http://192.168.137.1:8000  (join the laptop hotspot)'
if (-not $NoWeb) { Write-Output '  Web app:         http://localhost:4200' }
Write-Output 'Close those windows (or press Ctrl+C in them) to stop.'
