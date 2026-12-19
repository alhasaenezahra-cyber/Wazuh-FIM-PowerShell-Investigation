# Wazuh real-time file integrity monitoring

**Author:** Zahra  
**Environment:** Authorised home laboratory  
**Lab dates:** 18 and 19 December 2026

## Investigations

| Date | Exercise | Contribution and observed result |
| --- | --- | --- |
| 18 December 2026 | [GUI-based FIM validation](docs/soc-investigation.md) | Zahra created, modified and deleted a file through the Windows GUI. Wazuh recorded five events for the three planned actions. |
| 19 December 2026 | [PowerShell-based FIM validation](docs/powershell-investigation.md) | Ammar demonstrated the activity. Zahra followed the exercise and reviewed three matching alerts. The file grew from 7 to 17 bytes, and independent reconstruction matched six recorded digests. |

Both exercises took place in an authorised home laboratory. The PowerShell investigation has its own [test script](scripts/Invoke-FimFileTest.ps1), [configuration example](config/syscheck.powershell.example.xml), [hash verifier](scripts/verify_fim_hashes.py) and [sanitised evidence report](evidence/wazuh-fim-powershell-report.pdf).

## Exercise 1 · GUI-based validation

I configured Wazuh to monitor a dedicated Windows test folder in real time. I then created, modified and deleted a test file and investigated the resulting alerts. Wazuh detected **all three planned actions** across **five observed events**. The file grew from **0 to 26 bytes** before deletion, and the modification alert reported changes to all three recorded hashes.

## Objectives

- Configure and validate directory-level file integrity monitoring (FIM) on a Windows endpoint.
- Correlate rules **554**, **550** and **553** with the authorised creation, modification and deletion tests.
- Compare timestamps, size and hash fields, assess the ATT&CK annotations and record a SOC disposition.

## Lab environment and architecture

| Component | Role |
| --- | --- |
| Proxmox | Hosted the Windows endpoint and Wazuh server VMs. |
| Windows 10 Pro VM | Ran Wazuh Agent 4.7.5 and contained the dedicated test folder. |
| Wazuh server and dashboard | Collected endpoint events, evaluated rules and displayed FIM alerts. |
| Analyst | Reviewed alerts and correlated them with the planned changes. |

```mermaid
flowchart LR
    subgraph Lab["Authorised home lab on Proxmox"]
        subgraph Endpoint["Windows 10 Pro VM"]
            Folder["Dedicated test folder"] -->|File changes| Agent["Wazuh agent 4.7.5"]
        end
        subgraph Platform["Wazuh server VM"]
            Manager["Event collection and rule evaluation"] --> Dashboard["Wazuh dashboard"]
        end
        Agent -->|FIM events| Manager
    end
    Dashboard -->|Alerts and file metadata| Analyst["SOC analyst"]
```

## Configuration and testing

1. Confirmed that the Windows agent service was **Running** with **Automatic** startup, and that the dashboard reported the agent as **Active**. The initial FIM inventory displayed 11 files and 6,494 Windows Registry entries.
2. Created an empty test folder on the desktop. Backed up the agent's `ossec.conf`, then added one directory entry to the existing `syscheck` block while preserving the other entries.
3. Corrected the XML closing tag before saving, restarted the agent service and checked that it returned to **Running**. The existing scheduled scan interval was 43,200 seconds (12 hours). The new folder used the separate real-time monitoring setting.
4. Created an empty text file and named it `Soc-Test.txt`. Saved a short training sentence to it, then deleted only that file. Each action was confined to the dedicated folder. No Windows system files were changed.

The [sanitised XML excerpt](config/syscheck.example.xml) uses a generic placeholder path. It illustrates the relevant settings for the existing `syscheck` block. [Wazuh FIM configuration documentation](https://documentation.wazuh.com/current/user-manual/capabilities/file-integrity/basic-settings.html)

## Results

| Planned test | Rule | Level | Observed outcome |
| --- | --- | --- | --- |
| Create | 554 | 5 (Low) | Named file reported as added in real time at 0 bytes. |
| Modify | 550 | 7 (Medium) | Size changed to 26 bytes. Modification time and MD5, SHA-1 and SHA-256 fields changed. |
| Delete | 553 | 7 (Medium) | File reported as deleted in real time. The alert retained the last recorded size of 26 bytes. |

The five-event view includes two additions, one modification and two deletions. The early events are consistent with renaming the initial default file. The three planned tests establish coverage for this exercise.

## SOC investigation

The alerts matched the expected test path, timing and actions. I classified them as **true detections of benign, authorised activity** and recorded that no escalation was necessary in this exercise. ATT&CK annotations describe behaviours that could matter in an investigation. The observed alerts supply no evidence of an attacker or destructive intent.

- [SOC investigation report, workflow, timeline and hash comparison](docs/soc-investigation.md)
- [Evidence register and screenshot references](docs/evidence-register.md)
- [Interview questions and model answers](docs/interview-preparation.md)

## Acknowledgements and disclaimer

This portfolio documents personal learning through an authorised home laboratory exercise using Wazuh and public MITRE ATT&CK references. It is an independent educational project. Third-party trademarks and materials remain the property of their respective owners.
