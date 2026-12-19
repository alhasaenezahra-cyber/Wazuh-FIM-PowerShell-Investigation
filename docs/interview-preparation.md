# Interview preparation

### 1. Walk me through your Wazuh FIM lab.

I added a dedicated Windows test folder to the agent's existing FIM configuration, kept the other settings and verified that the agent returned to Running after a restart. I performed a controlled create, modify and delete sequence, compared the alerts with the expected actions and documented the outcome.

### 2. How do real-time monitoring and the 12-hour scan interval relate?

The 43,200-second interval belonged to the scheduled FIM scan. The added directory had real-time monitoring enabled, so changes there produced alerts between scheduled scans. I verified the real-time mode in the recorded alert fields.

### 3. How did you verify the three tests?

I correlated rule 554 with creation, rule 550 with the save and rule 553 with deletion. The named file started at zero bytes, grew to 26 bytes, and was deleted. The modification alert showed changes to size, modification time and three hash fields.

### 4. Why were there five alerts for three planned tests?

The event list included an addition and deletion under the default filename and a separate addition under the final filename. That sequence is consistent with a rename. The source gives separate file events, so I recorded the rename as an inference.

### 5. What do the hash values tell you?

The reported MD5, SHA-1 and SHA-256 prefixes differed after the save. Together with the size change they support the recorded modification. I would need full digests and access to the specimen to perform an independent integrity comparison.

### 6. Why close a rule 553 alert that carried ATT&CK mappings?

The deletion affected the planned test file in the authorised folder and matched the exercise timing. The ATT&CK tags gave me context for how similar activity could be abused. I classified this event as a true detection of benign activity and documented the evidence and scope.

### 7. How would you investigate an unexplained change on a cloud-hosted Windows VM?

I would verify the alert scope and asset owner, check for an approved deployment or system change, then correlate the event with process, identity and relevant cloud audit telemetry where available. I would use the resulting timeline and impact assessment to decide whether to escalate under the response playbook.

### 8. How would you handle a similar alert affecting an NHS service?

I would check the affected asset and potential impact on clinical-service availability, then follow the organisation's incident process. I would preserve relevant evidence, minimise exposure of patient or staff data and coordinate disruptive actions with the appropriate incident and service owners. This is how I would apply the lab's triage method in that context.

[Investigation report](soc-investigation.md) · [Project overview](../README.md)
