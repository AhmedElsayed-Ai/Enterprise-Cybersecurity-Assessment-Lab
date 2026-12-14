# Enterprise Cybersecurity Assessment & Remediation Lab

**Ahmed Elsayed** · triOS College · Academic IT Portfolio · October–November 2026

A hands-on, authorized assessment of four student-controlled virtual machines, using Kali Linux as the assessment workstation. The project demonstrates vulnerability assessment, defensive configuration, service validation and evidence-based reporting. It is not a production penetration test.

## Results at a glance

**4 targets · 8 scanner reports · 23 → 13 high/medium/low findings** (log entries excluded; all QoD levels included). The approximately 43% decrease refers to scanner finding counts, not a measured reduction in business risk.

| Target | Baseline H / M / L | Retest H / M / L | Evidence |
|---|---:|---:|---|
| Windows Server 2022 | 0 / 0 / 2 | 0 / 0 / 1 | [Before](reports/Windows_Server_2022_BEFORE_OpenVAS.pdf) · [After](reports/Windows_Server_2022_AFTER_OpenVAS.pdf) |
| Fedora 44 + Zeek | 1 / 3 / 2 | 1 / 2 / 0 | [Before](reports/Fedora_44_BEFORE_OpenVAS.pdf) · [After](reports/Fedora_44_AFTER_OpenVAS.pdf) |
| Ubuntu 24.04 + Wazuh | 3 / 4 / 6 | 2 / 4 / 3 | [Before](reports/Ubuntu_Wazuh_BEFORE_OpenVAS.pdf) · [After](reports/Ubuntu_Wazuh_AFTER_OpenVAS.pdf) |
| Windows 11 | 0 / 0 / 2 | 0 / 0 / 0 | [Before](reports/Windows_11_BEFORE_OpenVAS.pdf) · [After](reports/Windows_11_AFTER_OpenVAS.pdf) |

## Architecture

```mermaid
flowchart TD
    K[Kali assessment workstation] --> N[Private virtual lab network]
    N --> W[Windows Server 2022]
    N --> F[Fedora 44 / Apache / Zeek]
    N --> U[Ubuntu 24.04 / Wazuh]
    N --> E[Windows 11]
    W -. endpoint agent .-> U
    E -. endpoint agent .-> U
```

## Work performed and verified observations

- **Windows Server 2022:** firewall and Defender checks, SMB signing, WinRM security settings; TCP timestamp finding absent in retest. Unauthenticated WinRM returned HTTP 401 with Negotiate.
- **Fedora 44:** Apache TRACE disabled (HTTP 405), firewall and TCP/ICMP timestamp hardening, Zeek monitoring. TRACE finding (CVSS 5.8, QoD 99%) absent in retest. Later access-control validation returned HTTP 403 for a previously accessible default Apache file; this change postdates both scans.
- **Ubuntu / Wazuh:** enrollment closed after endpoint onboarding; manager and active endpoints verified. Initial Wazuh enrollment finding (CVSS 7.5, QoD 99%) absent in retest. Dashboard API returned HTTP 401 without authentication on the tested endpoint.
- **Windows 11:** Defender, firewall and agent checks; TCP timestamp finding absent in retest. Selected administrative ports were filtered; HTTPAPI returned 503. This is not proof of authentication enforcement.

## Visual evidence

### Scanner findings and completed scan tasks
![Baseline overview](screenshots/openvas_baseline_findings_overview.png)
![Completed scan tasks](screenshots/openvas_four_tasks_complete.png)

### Defensive validation
![Fedora TRACE and firewall validation](screenshots/fedora_trace_and_firewall_validation.png)
![Ubuntu scan findings](screenshots/openvas_ubuntu_low_qod_findings.png)

[Full screenshot inventory](docs/evidence.md) · [Assessment methodology and limitations](docs/methodology.md)

## Tools

Greenbone/OpenVAS, Nmap, Nikto, Lynis, testssl.sh, Windows Defender, Windows Firewall, Apache, Zeek and Wazuh.

## Technical deep dive

The detailed implementation guide covers the service inventory, five-stage assessment workflow, host-by-host hardening, independent validation, supplementary audits and unresolved findings. Lynis completed 262 checks (67/100 hardening index), and Nikto recorded 8,277 requests, 10 observations and no scanner errors.

**[Detailed technical implementation and validation](docs/technical-implementation.md)**

## Limitations

Three high and six medium findings remained after scanning; many Linux SSH matches had low QoD (30–50%) and require vendor-specific validation. A Windows 11 scan showing no non-log findings is not a guarantee of security. No host compromise, credential attack, exploit chain or data exfiltration was demonstrated. No backup/restore cycle was verified. Scanner reports are included as portfolio copies; four contain a removed scanner-probe password marker. No course instructions or raw credential files are published.
