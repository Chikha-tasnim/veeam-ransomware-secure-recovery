<#
    04_verify_and_containment.ps1
    After the attack: verification.  After Secure Restore: containment.
    Run as Administrator on TARGET-PC.
#>

# ---------- Post-attack verification ----------
$note = Get-Item C:\CompanyData\README_RESTORE_FILES.txt
Write-Host "ATTACK TIME (T0):" $note.LastWriteTime -ForegroundColor Red
Write-Host "Encrypted (.locked) files:" (Get-ChildItem C:\CompanyData -Recurse -Filter *.locked).Count -ForegroundColor Yellow
Write-Host "EICAR file present:" (Test-Path C:\CompanyData\Finance\tool.com) -ForegroundColor Cyan

# ---------- Containment (run AFTER Veeam Secure Restore) ----------
# Removes the residual ransomware artifacts the attack added after the clean backup.
Get-ChildItem C:\CompanyData -Recurse -Include *.locked | Remove-Item -Force
Remove-Item C:\CompanyData\README_RESTORE_FILES.txt -Force -ErrorAction SilentlyContinue
Remove-Item C:\CompanyData\Finance\tool.com        -Force -ErrorAction SilentlyContinue

Write-Host "Remaining .locked:" (Get-ChildItem C:\CompanyData -Recurse -Filter *.locked).Count -ForegroundColor Green
Write-Host "EICAR present:"     (Test-Path C:\CompanyData\Finance\tool.com) -ForegroundColor Green
Write-Host "Clean files total:" (Get-ChildItem C:\CompanyData -Recurse -File).Count -ForegroundColor Cyan

# ---------- Optional: prove recovery against the baseline ----------
# Get-ChildItem C:\CompanyData -Recurse -File | Get-FileHash -Algorithm SHA256 |
#   Export-Csv C:\Evidence\after_restore_hashes.csv -NoTypeInformation
# Compare-Object (Import-Csv C:\Evidence\baseline_hashes.csv) (Import-Csv C:\Evidence\after_restore_hashes.csv) -Property Hash
