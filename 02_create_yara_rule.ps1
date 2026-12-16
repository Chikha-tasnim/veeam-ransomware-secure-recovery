<#
    02_create_yara_rule.ps1
    Creates the custom YARA rule in the Veeam YaraRules folder (run on VEEAM-SERVER).
    This enables OFFLINE malware detection (no Internet / signature database needed).
#>

$yara = @'
rule Lab_Ransomware_Simulation
{
    meta:
        description = "Detects lab ransomware simulation artifacts"
        author      = "Tasnim Chikha"
    strings:
        $r1    = "YOUR FILES HAVE BEEN ENCRYPTED" ascii wide nocase
        $r2    = "LAB-SIMULATION" ascii wide
        $r3    = "README_RESTORE_FILES" ascii wide
        $eicar = "EICAR-STANDARD-ANTIVIRUS-TEST-FILE"
    condition:
        any of them
}
'@

$dir = "C:\Program Files\Veeam\Backup and Replication\Backup\YaraRules"
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$yara | Out-File -Encoding ascii "$dir\Lab_Ransomware.yar"
Write-Host "YARA rule created:" -ForegroundColor Green
Get-Content "$dir\Lab_Ransomware.yar"
