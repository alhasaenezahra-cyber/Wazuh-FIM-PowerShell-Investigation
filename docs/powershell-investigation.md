# PowerShell file integrity investigation

**Exercise date:** 19 December 2026  
**Environment:** Authorised home laboratory, Windows VM on Proxmox with Wazuh FIM  
**Contribution:** Ammar demonstrated the PowerShell activity. Zahra followed the exercise and reviewed the evidence for her SOC portfolio.  
**Disposition:** All three planned actions were detected. The alerts were consistent with benign, authorised laboratory activity.

## Recorded configuration

The demonstrator added a real-time directory entry for `C:\FIM-Lab` to the existing `syscheck` block, preserving the other monitoring entries. The report records a restart of `WazuhSvc` and a subsequent **Running** service state. A backup command was observed, with its timing relative to the save unconfirmed. The alerts for the test path corroborate the new scope.

## Alert timeline and evidence correlation

All times are dashboard times on 19 December 2026. The source does not specify a time zone. The events share the same monitored path, `C:\FIM-Lab\test.txt`.

| Time | Observed event | Rule | Wazuh level | File size and evidence |
| --- | --- | --- | --- | --- |
| 15:11:59 | Added | 554 | 5 (Low) | 7 bytes and the original digests. |
| 15:42:14 | Modified | 550 | 7 (Medium) | 7 to 17 bytes. Size, modification time and all three digests changed. |
| 16:02:43 | Deleted | 553 | 7 (Medium) | Last known size of 17 bytes. Modification time and SHA-256 matched the modified state. |

The event list (source p. 1, figure 1) establishes the three-event sequence. The event-detail extracts (source p. 2, sections 01–03) connect the path, rule IDs and file attributes across the lifecycle. The matching last-known metadata ties the deletion alert to the edited state. The Wazuh rule level is separate from the SOC disposition.

## Independent hash verification

| Algorithm | Original, 7 bytes | After append, 17 bytes |
| --- | --- | --- |
| MD5 | `b73bf7d3ba1a517644661bc4bcd85f9a` | `c6f6f80f0d6dc17da869dddb7b9cb952` |
| SHA-1 | `fedd18797811a4af659678ea5db618f8dc91480b` | `d4b08f656a690bbd79e8c563a9b813ef3d8900e0` |
| SHA-256 | `05ade08fcfb104f40b2536a14dfcd6e916d643f5cf8044b19028b607ae8f4908` | `49303dce19c1a8b1f38b22e1cfe44d29ba0a1a93b72629463d3f1a71619596c0` |

Run `python scripts/verify_fim_hashes.py` with Python 3.9 or later. The verifier hashes the literal bytes `Hello\r\n` and `Hello\r\nModified\r\n`, compares them to the six digests transcribed on source p. 3 and returns a non-zero exit status for a mismatch. All six matched when independently recalculated. This validates the reconstruction of the two known byte sequences. No deleted file was recovered.

## ATT&CK and SOC assessment

| Rule | Mapping in the source | Analytical interpretation |
| --- | --- | --- |
| 550 | [T1565.001 Stored Data Manipulation](https://attack.mitre.org/techniques/T1565/001/) | A change to stored data could merit investigation when unexpected. This append matched the lab plan. |
| 553 | [T1070.004 File Deletion](https://attack.mitre.org/techniques/T1070/004/) and [T1485 Data Destruction](https://attack.mitre.org/techniques/T1485/) | An unexpected deletion can raise questions about concealment or availability. This deletion was scoped to one planned test file. |

The observed path, sequence and change in attributes support closure as a benign true detection for this exercise. Technique labels and rule levels alone cannot establish attacker intent, compromise or actor identity. For unexpected operational activity, correlate the event with change records, Windows file-access auditing and endpoint process telemetry. Assess scope and impact using the organisation's escalation criteria.

## Recommended lab reproduction

1. Create an empty, dedicated `C:\FIM-Lab` on an authorised Windows lab VM. Back up `ossec.conf` before editing. Add the [example directory entry](../config/syscheck.powershell.example.xml) to the existing `syscheck` block.
2. Restart `WazuhSvc`, confirm it is running and wait for initial FIM scanning to complete.
3. Run the commands below separately. After each stage, verify the path, timestamp, real-time mode and expected rule in Wazuh before continuing.

```powershell
.\scripts\Invoke-FimFileTest.ps1 -Stage Create  # Expect rule 554
.\scripts\Invoke-FimFileTest.ps1 -Stage Modify  # Expect rule 550
.\scripts\Invoke-FimFileTest.ps1 -Stage Delete  # Expect rule 553
```

The [test script](../scripts/Invoke-FimFileTest.ps1) is a reusable reproduction aid. It writes explicit CRLF bytes and checks the expected test contents before append or deletion. It supports `-WhatIf`.

[Sanitised evidence report](../evidence/wazuh-fim-powershell-report.pdf) · [18 December GUI investigation](soc-investigation.md) · [Project overview](../README.md)
