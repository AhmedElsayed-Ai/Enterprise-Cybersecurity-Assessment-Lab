# Ahmed Elsayed — IT3B academic lab
# Reconstructed read-only review based on documented Windows controls.
# Exact original PowerShell transcript is unavailable; this wrapper was not run.
# Run on the authorized Windows lab host with appropriate privileges.

Get-NetFirewallProfile | Select-Object Name, Enabled
Get-MpComputerStatus | Select-Object AntivirusEnabled, RealTimeProtectionEnabled
Get-SmbServerConfiguration | Select-Object EnableSMB1Protocol, RequireSecuritySignature
Get-Service -Name WinRM -ErrorAction SilentlyContinue
netsh interface tcp show global
# WinRM settings, where WSMan is available:
if (Test-Path WSMan:\localhost\Service) {
    Get-Item WSMan:\localhost\Service\Auth\Basic
    Get-Item WSMan:\localhost\Service\AllowUnencrypted
}
