[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'Enable-Hotspot.ps1')
if ($LASTEXITCODE -ne 0) { throw 'Mobile hotspot could not be enabled.' }
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
if (-not (Test-Path -LiteralPath $python)) { throw 'Create the project Python environment first; see README.md.' }
Push-Location -LiteralPath $projectRoot
try {
    & $python -m freshlife.local_server
    if ($LASTEXITCODE -ne 0) { throw 'The hotspot backend stopped with an error.' }
} finally {
    Pop-Location
}
