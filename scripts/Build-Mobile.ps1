[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
& $python (Join-Path $PSScriptRoot 'export_client_config.py')
if ($LASTEXITCODE -ne 0) { throw 'Public configuration export failed.' }
Push-Location -LiteralPath (Join-Path $projectRoot 'apps\mobile')
try {
    & flutter build apk --debug --target-platform android-arm64 --dart-define-from-file=.env
    if ($LASTEXITCODE -ne 0) { throw 'Mobile build failed.' }
} finally {
    Pop-Location
}
