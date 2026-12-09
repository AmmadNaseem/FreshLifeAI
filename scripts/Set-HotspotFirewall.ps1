#Requires -RunAsAdministrator
[CmdletBinding()]
param(
    [ValidateRange(1024, 65535)][int]$Port
)
$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
$python = Join-Path $projectRoot '.venv\Scripts\python.exe'
$configuration = & $python (Join-Path $PSScriptRoot 'export_client_config.py') --firewall
if ($LASTEXITCODE -ne 0) { throw 'Could not load firewall settings from the project environment.' }
$settings = $configuration | ConvertFrom-Json
if (-not $PSBoundParameters.ContainsKey('Port')) { $Port = $settings.port }
$ruleName = "FreshLifeAI-Hotspot-$Port"
$parameters = @{
    Direction = 'Inbound'
    Action = 'Allow'
    Protocol = 'TCP'
    LocalPort = $Port
    LocalAddress = $settings.host
    RemoteAddress = $settings.subnet
    Profile = 'Any'
    Enabled = 'True'
}
$existing = Get-NetFirewallRule -Name $ruleName -ErrorAction SilentlyContinue
if ($null -eq $existing) {
    New-NetFirewallRule -Name $ruleName -DisplayName 'FreshLife AI — laptop hotspot only' @parameters | Out-Null
} else {
    Set-NetFirewallRule -Name $ruleName @parameters | Out-Null
}
Write-Output "Allowed TCP $Port only to $($settings.host) from the hotspot subnet $($settings.subnet)."
