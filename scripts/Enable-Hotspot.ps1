[CmdletBinding()]
param([switch]$Restart)
$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop') {
    $arguments = @('-NoLogo', '-NoProfile', '-File', $PSCommandPath)
    if ($Restart) { $arguments += '-Restart' }
    & "$env:WINDIR\System32\WindowsPowerShell\v1.0\powershell.exe" @arguments
    exit $LASTEXITCODE
}
Add-Type -AssemblyName System.Runtime.WindowsRuntime
$null = [Windows.Networking.Connectivity.NetworkInformation,Windows,ContentType=WindowsRuntime]
$null = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager,Windows.Networking.NetworkOperators,ContentType=WindowsRuntime]
$null = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringOperationResult,Windows.Networking.NetworkOperators,ContentType=WindowsRuntime]
$profile = [Windows.Networking.Connectivity.NetworkInformation]::GetInternetConnectionProfile()
if ($null -eq $profile) { throw 'Connect the laptop to Wi-Fi or Ethernet, then enable Mobile hotspot.' }
$manager = [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager]::CreateFromConnectionProfile($profile)
if ([Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager]::IsNoConnectionsTimeoutEnabled()) {
    [Windows.Networking.NetworkOperators.NetworkOperatorTetheringManager]::DisableNoConnectionsTimeout()
}
function Wait-HotspotOperation($Operation) {
    $method = [System.WindowsRuntimeSystemExtensions].GetMethods() | Where-Object {
        $_.Name -eq 'AsTask' -and $_.IsGenericMethod -and
        $_.GetParameters().Count -eq 1 -and $_.GetParameters()[0].ParameterType.Name -eq 'IAsyncOperation`1'
    } | Select-Object -First 1
    if ($null -eq $method) { throw 'Windows could not load its hotspot asynchronous operation adapter.' }
    $task = $method.MakeGenericMethod([Windows.Networking.NetworkOperators.NetworkOperatorTetheringOperationResult]).Invoke($null, @($Operation))
    $result = $task.GetAwaiter().GetResult()
    if ($result.Status.ToString() -ne 'Success') { throw "Hotspot operation failed: $($result.Status)" }
}
if ($Restart -and $manager.TetheringOperationalState.ToString() -eq 'On') {
    Wait-HotspotOperation ($manager.StopTetheringAsync())
}
if ($manager.TetheringOperationalState.ToString() -ne 'On') {
    Wait-HotspotOperation ($manager.StartTetheringAsync())
}
$configuration = $manager.GetCurrentAccessPointConfiguration()
Write-Output "Hotspot enabled: $($configuration.Ssid)"
Write-Output "Connected devices: $($manager.ClientCount). Automatic shutoff when idle is disabled for testing."
Write-Output 'View its existing password in Windows Settings > Network & internet > Mobile hotspot.'
exit 0
