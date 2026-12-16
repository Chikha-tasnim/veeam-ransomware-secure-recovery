rule Lab_Ransomware_Simulation
{
    meta:
        description = "Detects the lab ransomware simulation artifacts (ransom note + EICAR)"
        author      = "Tasnim Chikha"
        reference   = "Academic lab - Veeam Secure Restore project"
        purpose     = "Offline detection (no Internet / no signature database required)"

    strings:
        $r1    = "YOUR FILES HAVE BEEN ENCRYPTED" ascii wide nocase
        $r2    = "LAB-SIMULATION" ascii wide
        $r3    = "README_RESTORE_FILES" ascii wide
        $eicar = "EICAR-STANDARD-ANTIVIRUS-TEST-FILE"

    condition:
        any of them
}
