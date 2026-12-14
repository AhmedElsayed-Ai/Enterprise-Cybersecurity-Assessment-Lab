# Enterprise Cybersecurity Assessment & Remediation Lab

**Ahmed Elsayed** · triOS College · Academic IT Portfolio · October–November 2026

Hands-on authorized assessment of four student-controlled virtual machines, using Kali Linux as the assessment workstation. The project demonstrates vulnerability assessment, defensive configuration, service validation and evidence-based reporting. It is not a production penetration test.

## Results at a glance

**4 targets · 8 scanner reports reviewed · 23 → 13 high/medium/low findings** (log entries excluded; all QoD levels included).

| Target | Baseline H / M / L | Retest H / M / L |
|---|---:|---:|
| Windows Server 2022 | 0 / 0 / 2 | 0 / 0 / 1 |
| Fedora 44 + Zeek | 1 / 3 / 2 | 1 / 2 / 0 |
| Ubuntu 24.04 + Wazuh | 3 / 4 / 6 | 2 / 4 / 3 |
| Windows 11 | 0 / 0 / 2 | 0 / 0 / 0 |

The 43.5% decrease refers to scanner finding counts, not a measured reduction in business risk.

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

## Evidence and documentation

- [Assessment methodology and limitations](docs/methodology.md)
- [Report and screenshot evidence inventory](docs/evidence.md)
- [Wazuh SIEM case study](https://github.com/AhmedElsayed-Ai/Wazuh-SIEM-Security-Monitoring-Lab)

The source PDF reports and screenshots are reviewed artifacts from the academic submission. This repository currently contains their documented findings; the original binary files are not yet attached.

## Tools

Greenbone/OpenVAS, Nmap, Nikto, Lynis, testssl.sh, Windows Defender, Windows Firewall, Apache, Zeek and Wazuh.

## Limitations

Three high and six medium findings remained after scanning; many Linux SSH matches had low QoD (30–50%) and require vendor-specific validation. A Windows 11 scan showing no non-log findings is not a guarantee of security. No host compromise, credential attack, exploit chain or data exfiltration was demonstrated. No backup/restore cycle was verified. No course instructions or raw credential files are published.
