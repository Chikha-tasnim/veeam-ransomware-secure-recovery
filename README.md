# Ransomware Simulation & Secure Recovery with Veeam Backup & Replication

This is my final cybersecurity lab project. I built a small isolated environment, hit it with a ransomware attack on purpose, and then recovered everything cleanly using Veeam Backup & Replication — no ransom, no data loss. The whole point was to show that good backups, not luck, are what save you from ransomware.

![Platform](https://img.shields.io/badge/VMware-Workstation%2017-blue)
![Veeam](https://img.shields.io/badge/Veeam-Backup%20%26%20Replication%2013-00b336)
![Detection](https://img.shields.io/badge/Detection-YARA%20(offline)-orange)
![License](https://img.shields.io/badge/License-MIT-lightgrey)

## A quick note before anything else

The attack script here is a **controlled, reversible simulation** that I ran only inside an **isolated lab with no Internet**. It uses AES with a hard-coded key and the standard harmless EICAR test string — it is not real malware. Please don't run it on a real machine. It exists to demonstrate recovery, nothing else.

## What this project is about

Ransomware encrypts your files and usually tries to wipe your backups too, so you're stuck paying. I wanted to prove the opposite: with the right setup you can detect the attack and roll back to a clean state in seconds. The project walks through the full cycle — protect, attack, detect, recover, verify, and measure.

## The lab

![Architecture](architecture.png)

| Machine | Role | OS | IP |
|---|---|---|---|
| VEEAM-SERVER | Backup server + repository | Windows Server 2022 | 192.168.100.10 |
| TARGET-PC | Protected workstation | Windows 11 Enterprise (vTPM) | 192.168.100.20 |
| Network | Isolated host-only (VMnet2) | 192.168.100.0/24 | no DHCP, no Internet |

I kept the backups on a separate disk (R:) so they stay safe even if the workstation is fully compromised.

## How it went, step by step

1. Set up the isolated network, the two VMs, and a dedicated backup repository.
2. Installed Veeam (NFR Premium), turned on malware detection, added a custom YARA rule, deployed the agent and created the backup job.
3. Took a clean backup *before* doing anything — this is the trusted restore point.
4. Ran the attack: AES-256 encryption of the files, the EICAR test file, and a ransom note. I noted the attack time as T0.
5. Ran a second backup that captured the infected state (so now there are clean and infected restore points).
6. Detection: the offline YARA scan flagged the infected restore point and confirmed the last clean one.
7. Secure Restore from the clean point, then cleaned up the leftover artifacts.
8. Measured the recovery (RTO / RPO) and checked the files against a SHA-256 baseline.

| Attack | Detection | Recovery |
|---|---|---|
| ![attack](attack_verification.png) | ![yara](yara_detection.png) | ![recovery](recovery_verified.png) |

## Results

![Timeline](rto_rpo_timeline.png)

| Metric | Value | What it means |
|---|---|---|
| RPO | ~1h 44m | How much data I could have lost (last clean backup → attack) |
| RTO (restore) | ~10 seconds | File-level restore, 0 errors |
| RTO (end-to-end) | ~25 min | From spotting it to a verified recovery |
| Data loss | 0 | Fully recovered, no ransom paid |

## Why YARA instead of the built-in scanner

Veeam's signature scanner wants to download an up-to-date threat database from the Internet, and my lab has no Internet on purpose. So I wrote a small YARA rule that works completely offline and matches the ransom note and EICAR file. That's what caught the infected restore point.

## What's in here

- `README.md` — this file
- `01_setup_and_baseline.ps1` — network check and SHA-256 baseline
- `02_create_yara_rule.ps1` — installs the YARA rule into Veeam
- `03_attack_simulation.ps1` — the ransomware simulation (lab only)
- `04_verify_and_containment.ps1` — verification and cleanup
- `Lab_Ransomware.yar` — the offline detection rule
- `Ransomware_Veeam_Report.docx` — full write-up
- `Ransomware_Veeam_Presentation.pptx` — the slides I presented
- the `.png` files — architecture, timeline and screenshots

## Author

Tasnim Chikha — Cybersecurity Engineering, École Polytechnique de Sousse (2026).

Licensed under MIT. This is an academic project.
