# Methodology and validation

1. Inventory the four authorized targets and identify accessible services.
2. Establish a baseline using Greenbone/OpenVAS; distinguish severity from quality of detection (QoD).
3. Apply defensive configuration changes using platform administration tools.
4. Repeat scanner assessment and compare results at the same reporting threshold (QoD >= 0).
5. Perform limited service access checks and document observed HTTP responses; distinguish access rejection from a successful exploit.
6. Record residual issues and propose patching, access review, backup testing and monitoring as future work.

## Interpretation

The eight reports are dated October 30–31, 2026 (UTC). Follow-up HTTP validation was performed November 2. The later Fedora HTTP 403 response is not included in the earlier scanner comparison. High/medium/low counts are scanner observations and may include false positives; logs are excluded from the 23-to-13 comparison. SSH alerts remain unresolved pending vendor-specific validation. No claim of successful exploitation or production SOC work is made.

## Professional relevance

System inventory, security configuration, evidence-based troubleshooting, incident documentation, vulnerability triage, remediation and retest are directly transferable to junior IT infrastructure and security support roles.
