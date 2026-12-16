<#
    01_setup_and_baseline.ps1
    Lab preparation: static IP, connectivity test, test data and integrity baseline.
    Run as Administrator. Academic lab use only (isolated VMnet2 network).
#>

# --- Static IP (VEEAM-SERVER = .10 ; TARGET-PC = .20) ---
# New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.10 -PrefixLength 24   # on VEEAM-SERVER
# New-NetIPAddress -InterfaceAlias "Ethernet0" -IPAddress 192.168.100.20 -PrefixLength 24   # on TARGET-PC

# --- Connectivity test ---
ping 192.168.100.20
Test-NetConnection 192.168.100.20 -Port 445   # SMB used by the Veeam Agent

# --- Integrity baseline: SHA-256 of every protected file (run on TARGET-PC) ---
New-Item -ItemType Directory -Force -Path C:\Evidence | Out-Null
Get-ChildItem C:\CompanyData -Recurse -File |
    Get-FileHash -Algorithm SHA256 |
    Export-Csv C:\Evidence\baseline_hashes.csv -NoTypeInformation
Write-Host "Baseline hashes saved to C:\Evidence\baseline_hashes.csv" -ForegroundColor Green

# --- (Troubleshooting helpers used during the lab) ---
# slmgr /rearm ; slmgr /ato ; slmgr /dlv                       # reset / activate Windows evaluation licence
# powercfg /change standby-timeout-ac 0 ; powercfg /setactive SCHEME_MIN   # stop the VM from sleeping
# Get-Service *postgres*, Veeam* | Where-Object Status -ne 'Running' | Start-Service   # start Veeam services
