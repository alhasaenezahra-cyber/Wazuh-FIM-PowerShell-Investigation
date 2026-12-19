# SOC investigation report

| Field | Finding |
| --- | --- |
| Case | Wazuh real-time FIM validation |
| Date and scope | 18 December 2026. One Windows endpoint and one dedicated folder in an authorised home laboratory. |
| Trigger | Wazuh reported file additions, modification and deletions during the planned exercise. |
| Disposition | Closed as true detections of benign, authorised activity. |
| Escalation | None required for the observed test events. |

## Investigation workflow

```mermaid
flowchart TD
    Alert["Review Wazuh FIM alerts"] --> Scope["Check endpoint, path, time and rule"]
    Scope --> Compare["Correlate event sequence, size and hash fields"]
    Compare --> Context{"Do the events match the authorised test?"}
    Context -->|Yes, observed lab outcome| Close["Record benign activity and close"]
    Context -->|Unexpected or unclear| Corroborate["Check change records and correlate endpoint telemetry"]
    Corroborate --> Assess["Assess scope and impact, then follow escalation criteria"]
```

The unexpected branch illustrates a SOC workflow for a different case. For this exercise, the observed path was review, correlation and closure.

## Event timeline

Times are dashboard local time as transcribed in the source. The time zone was unspecified. The timeline preserves the reported precision.

| Time | Event | Object | Rule / level |
| --- | --- | --- | --- |
| 22:55:22 (approx.) | Added | Default new text document | 554 / 5 |
| 22:56:04 (approx.) | Deleted | Default new text document | 553 / 7 |
| 22:56:04.744 | Added | `soc-test.txt` | 554 / 5 |
| 23:03:22.676 | Modified | `soc-test.txt` | 550 / 7 |
| 23:28:35.212 | Deleted | `soc-test.txt` | 553 / 7 |

The default-name addition and deletion followed by the named addition are consistent with a rename. The records show separate file events, so the rename is inferred. The table uses the dashboard's displayed casing for the test filename.

## Rule and file metadata

| Rule | Meaning | Decoder | Mode | Size |
| --- | --- | --- | --- | --- |
| 554 | File added | `syscheck_new_entry` | `realtime` | 0 bytes for the named file |
| 550 | Integrity checksum changed | `syscheck_integrity_changed` | `realtime` | 0 to 26 bytes |
| 553 | File deleted | `syscheck_deleted` | `realtime` | 26 bytes, last known for the named file |

## Hash comparison

| Algorithm | Before modification | After modification |
| --- | --- | --- |
| MD5 | `d41d8cd9…` | `131e67c8…` |
| SHA-1 | `da39a3ee…` | `dae1d231…` |
| SHA-256 | `e3b0c442…` | `b7727879…` |

The source provides prefixes only. All three displayed hash fields changed alongside size and modification time (`mtime`), consistent with the authorised save. The prefixes support comparison of the transcribed fields. Independent file verification would require the full digests and specimen. The deletion alert describes last known metadata.

## MITRE ATT&CK interpretation

| Rule | Mapping recorded in the dashboard | Relevance to triage |
| --- | --- | --- |
| 550 | T1565.001 Stored Data Manipulation, Impact | Unexpected modification of sensitive data could warrant an integrity investigation. This save matched the planned exercise. |
| 553 | T1070.004 File Deletion, Defense Evasion | Deletion can remove traces of earlier activity. Here it matched the planned removal of a single test file. |
| 553 | T1485 Data Destruction, Impact | Destructive intent or impact on availability would require corroboration. The test provides evidence only of the planned file deletion. |

The dashboard's recorded tactic label for T1070.004 was **Defense Evasion**. The linked MITRE entry uses **Stealth**. No mapping for rule 554 is transcribed in the source. Technique tags and Wazuh rule levels are inputs to triage. File ownership and permissions describe the object and cannot identify who made a change. [T1565.001](https://attack.mitre.org/techniques/T1565/001/) · [T1070.004](https://attack.mitre.org/techniques/T1070/004/) · [T1485](https://attack.mitre.org/techniques/T1485/)

## Disposition and limits

The affected path, event sequence and reported attributes matched the known authorised actions. The investigation covers the five recorded events and makes no assessment of activity elsewhere on the endpoint. The available records do not establish the initiating process or independently attribute the actions to a user.

In an operational SOC, an unexpected change would warrant checking authorisation and asset criticality and seeking corroborating process, logon or file-access telemetry where available. Escalation would follow the organisation's playbook if the evidence indicated unauthorised change or material impact.

[Evidence register](evidence-register.md) · [Project overview](../README.md)
