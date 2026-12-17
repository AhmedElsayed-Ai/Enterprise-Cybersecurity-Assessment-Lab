# Enterprise Cybersecurity Assessment & Remediation Lab

**Ahmed Elsayed | triOS College — IT3B Cybersecurity Final Project | October–November 2026**

[Ahmed Elsayed — Personal Website & Technical Portfolio](https://ahmedelsayed-ai.github.io/AhmedElsayed-Ai/)

## Project overview

This multi-week academic project involved building and administering a five-VM training environment, assessing four Windows and Linux targets from Kali Linux, investigating security findings, applying defensive changes, recovering services when problems occurred, retesting controls and documenting the evidence. The final documented assessment period was October 22–November 2, 2026; the eight exported scanner reports are dated October 30–31 (UTC).

My objective was not simply to run a vulnerability scanner, but to understand why a finding occurred, how to change the affected configuration without breaking required services, and how to verify the result using independent evidence.

**Scope:** student-controlled virtual machines only. This was an academic, non-destructive security assessment, not a production penetration test or a demonstration of successful exploitation.

## Assessment outcomes at a glance

| 4 assessed hosts | 8 OpenVAS PDFs | 14 original validation logs reviewed | 23 → 13 non-log findings |
| :---: | :---: | :---: | :---: |

**Independent validation:** Fedora default documentation changed from HTTP 200 to 403; Wazuh API returned 401; enrollment 1515 was closed while agent transport 1514 remained reachable. Windows 11 port 5357 remained open and returned HTTP 503 to the selected request.

[Independent validation and handover](docs/independent-validation.md) · [Test matrix (CSV)](evidence/validation-results.csv) · [Selected original output](evidence/selected-validation-output.txt)

## Project navigation

- [Phase 1 — Lab design and system deployment](#phase-1--lab-design-and-system-deployment)
- [Phase 2 — Service discovery and baseline assessment](#phase-2--service-discovery-and-baseline-assessment)
- [Phase 3 — Host-by-host remediation](#phase-3--host-by-host-remediation)
- [Phase 4 — Supplementary security audits](#phase-4--supplementary-security-audits)
- [Phase 5 — Retesting and final results](#phase-5--retesting-and-final-results)
- [Phase 6 — Documentation and operational handover](#phase-6--documentation-and-operational-handover)
- [Original evidence inventory](docs/evidence.md)
- [Technical implementation reference](docs/technical-implementation.md)

## Phase 1 — Lab design and system deployment

### 1.1 Infrastructure

The lab used VMware and a private IPv4 subnet (192.168.194.0/24). NAT was observed; complete isolation from other networks was not independently verified. Each VM had a distinct purpose so that Windows security, Linux security, centralized monitoring and network assessment could be investigated together.

```mermaid
flowchart TD
    K["Kali Linux — assessment workstation"] --> N["VMware NAT lab network"]
    N --> W["Windows Server 2022 — management and SMB"]
    N --> F["Fedora 44 — Apache, SSH, Zeek"]
    N --> U["Ubuntu 24.04 — Wazuh manager, indexer, dashboard, Filebeat"]
    N --> E["Windows 11 — monitored endpoint"]
    W -. "Agent 002 / TCP 1514" .-> U
    E -. "Agent 003 / TCP 1514" .-> U
```

| Virtual machine | Lab IP | Purpose |
| --- | --- | --- |
| Kali Linux | 192.168.194.130 | Authorized scanning and validation workstation |
| Windows Server 2022 | 192.168.194.134 | Windows management, SMB and endpoint security |
| Fedora 44 | 192.168.194.135 | Apache web server, SSH and Zeek network monitoring |
| Ubuntu 24.04 LTS | 192.168.194.132 | Centralized Wazuh monitoring infrastructure |
| Windows 11 | 192.168.194.150 | Client operating system and monitored endpoint |

### 1.2 Deployment and initial troubleshooting

**Fedora installation:** the initial live-mode installation attempt encountered “Connection has timed out.” Fedora was subsequently installed and the web/SSH services became reachable. The retained project history does not establish the precise root cause of the original timeout.

**Zeek setup:** during configuration, the command `zeekctl` was not found. Rather than treating that error as proof that Zeek was absent, I worked with the installed Zeek environment and the `zeek-lab.service` systemd service. The subsequent service state was active/enabled, with network logs reported on interface ens160. Zeek 6.0.4 was documented; an independent packet capture or full log export is not included in this portfolio.

**Wazuh setup and recovery:** the Ubuntu VM hosted the manager, indexer, dashboard and Filebeat. During the project, dashboard/indexer availability failed and had to be recovered before security testing could continue. The indexer reported a corrupt-index exception, the old data was retained separately, and the service and security initialization were recovered. This is covered in depth in the [Wazuh monitoring and recovery project](https://github.com/AhmedElsayed-Ai/Wazuh-SIEM-Security-Monitoring-Lab). Two Windows agents were subsequently observed Active. Historical event-data restoration was not verified.

## Phase 2 — Service discovery and baseline assessment

### 2.1 Tools and investigation sequence

| Tool | Version / role | Purpose in the project |
| --- | --- | --- |
| Nmap | 7.99 | Host/service discovery, port state and HTTP/SSH protocol checks |
| Greenbone / OpenVAS | GVM | Full and Fast baseline and retest scans |
| Nikto | 2.6.1 | Apache web configuration assessment |
| Lynis | 3.1.7 | Fedora local security and configuration audit |
| testssl.sh | 3.2.4 | Wazuh HTTPS/TLS protocol, cipher and header review |
| Windows Defender / Firewall | Windows native tools | Verify endpoint protection and host firewall state |
| Zeek / Wazuh | Network and endpoint monitoring | Observe service operation and endpoint connectivity |

I first inventoried the systems and used service discovery to understand what was reachable. I then compared the scanner observations with local configuration, rather than assuming that an open port or a version banner proved exploitation. Nmap service and NSE checks documented on November 1 were used for post-change validation.

### 2.2 Observed service footprint after hardening

| Host | Reachable services | Interpretation |
| --- | --- | --- |
| Windows Server 2022 | TCP 5985 — HTTPAPI/WinRM | Remote management exposure requiring authorized access |
| Fedora | TCP 22 — OpenSSH; TCP 80 — Apache | SSH and HTTP services; web configuration and network monitoring assessed |
| Ubuntu Wazuh | TCP 22 — SSH; 443 — HTTPS; 1514 — agent transport | Enrollment TCP 1515 was closed after hardening |
| Windows 11 | TCP 5357 — HTTPAPI | WSD-related role suspected, not conclusively mapped |

### 2.3 Establishing the vulnerability baseline

Four initial OpenVAS scans and four follow-up scans were completed. I reviewed both **CVSS** (potential severity) and **Quality of Detection / QoD** (confidence in the scanner observation).

Key initial issues included the unprotected Wazuh enrollment service, Apache TRACE, TCP and ICMP timestamp information disclosure, and weak SSH MAC algorithms. Windows findings were primarily low-severity disclosure observations. Low-confidence SSH version matches required vendor-specific investigation rather than automatic classification as confirmed exploitable vulnerabilities.

![Baseline OpenVAS findings](screenshots/openvas_baseline_findings_overview.png)

## Phase 3 — Host-by-host remediation

### 3.1 Windows Server 2022 — remote management and host security

**Problem:** the remote management interface remained reachable on TCP 5985, and OpenVAS identified TCP timestamp information disclosure (CVSS 2.6). SMB and endpoint-protection configuration also required review.

**Diagnosis:** inspected WinRM, SMB, firewall, Defender and Wazuh agent status. The local configuration showed Basic authentication disabled and unencrypted WinRM communication disabled.

**Changes implemented:** required SMB signing, confirmed SMBv1 disabled, verified Windows Firewall and Defender real-time protection, and disabled TCP timestamps with Windows networking administration tools. Confirmed the Wazuh SRV2022 agent was connected.

**Verification:** the TCP timestamp finding was absent in the later scan. On November 2, an unauthenticated WinRM request returned HTTP 401 with Negotiate authentication; no remote execution or administrative access was obtained.

**Result:** scanner findings decreased from two low to one low. The remaining low-confidence IP-ID prediction observation (QoD 1%) needs validation. TCP 5985 remained reachable; restricting it to approved management sources is recommended. AD DS, DNS Server and IIS were not verified as installed in this specific project.

[Baseline PDF](reports/Windows_Server_2022_BEFORE_OpenVAS.pdf) · [Retest PDF](reports/Windows_Server_2022_AFTER_OpenVAS.pdf)

### 3.2 Fedora 44 — web server, firewall and Zeek

**Problem A — HTTP TRACE:** OpenVAS identified an enabled HTTP debugging method on Apache (CVSS 5.8, QoD 99%).

**Diagnosis:** reviewed Apache configuration and independently checked HTTP methods. The initial exposure was a web configuration issue, not evidence of a successful attack.

**Resolution:** set Apache TraceEnable Off, validated the configuration, reloaded the service and tested it again. The later TRACE request returned HTTP 405. Nmap and Nikto showed only GET, POST, HEAD and OPTIONS among the observed methods.

**Problem B — network exposure and information disclosure:** reviewed firewalld, temporary broad TCP/UDP ranges, TCP timestamp disclosure (CVSS 2.6) and ICMP timestamp replies (CVSS 2.1).

**Resolution:** removed the broad temporary port ranges, disabled IPv4 TCP timestamps and blocked ICMP timestamp requests in the active FedoraWorkstation firewall zone. Verified the firewall was active and SELinux enforcing.

**Problem C — exposed default Apache file:** Nikto identified the publicly accessible default icon documentation. On November 2 a controlled request returned HTTP 200; after applying an Apache location deny rule and reloading httpd, the same request returned HTTP 403. This was a later change and is not attributed to the earlier OpenVAS retest.

**Result:** the TRACE and timestamp findings were absent from the later report. The total changed from six to three non-log findings. Remaining SSH matches, patch review and missing appropriate security headers require further investigation. Zeek monitoring was documented as operating; full log analysis is not independently demonstrated here.

![Fedora TRACE and firewall verification](screenshots/fedora_trace_and_firewall_validation.png)

[Baseline PDF](reports/Fedora_44_BEFORE_OpenVAS.pdf) · [Retest PDF](reports/Fedora_44_AFTER_OpenVAS.pdf)

### 3.3 Ubuntu 24.04 — Wazuh monitoring infrastructure

**Problem A — unprotected enrollment:** OpenVAS detected an unauthenticated enrollment service on TCP 1515 (CVSS 7.5, QoD 99%). Leaving enrollment available unnecessarily increased the exposure of the monitoring infrastructure.

**Diagnosis:** distinguished the enrollment service from ongoing agent transport on TCP 1514 and checked the Windows agent state before applying changes.

**Resolution:** disabled ossec-authd enrollment after onboarding, restarted the manager and checked listening ports and remote reachability.

**Verification:** TCP 1515 was closed; TCP 1514 remained open. Windows Server 2022 and Windows 11 agents were observed Active. The original enrollment finding was absent from the later OpenVAS report.

**Problem B — weak SSH algorithms and timestamp disclosure:** removed weak 64-bit UMAC SSH variants, disabled TCP timestamps, and blocked ICMP timestamp requests. Configured an enabled systemd unit to restore the ICMP firewall rule. Reboot persistence was not explicitly tested.

**Verification:** later SSH enumeration did not show the weak variants; the remote ICMP check sent three timestamp requests and received zero replies.

**Problem C — dashboard and indexer reliability:** investigated an index corruption error, retained previous data and restored service operation. The old index data was not demonstrated to be restored. The [dedicated Wazuh case study](https://github.com/AhmedElsayed-Ai/Wazuh-SIEM-Security-Monitoring-Lab) records the error progression and recovery steps.

**Result:** findings decreased from 13 to 9. The dashboard API returned HTTP 401 in a later unauthenticated check. Remaining lower-confidence SSH matches, package database/journal corruption, security updates and HTTPS policy improvements need follow-up.

![Ubuntu latest scan](screenshots/openvas_ubuntu_latest_report.png)

![Ubuntu ICMP verification](screenshots/ubuntu_kali_icmp_timestamp_test.png)

[Baseline PDF](reports/Ubuntu_Wazuh_BEFORE_OpenVAS.pdf) · [Retest PDF](reports/Ubuntu_Wazuh_AFTER_OpenVAS.pdf)

### 3.4 Windows 11 — endpoint protection and exposure

**Problem:** OpenVAS reported TCP timestamp disclosure and service discovery exposed TCP 5357. The client also needed verification of protection and monitoring status.

**Diagnosis:** inspected Windows Firewall, Defender, SMB security and the Wazuh WIN11-LAB agent. The HTTPAPI service was observed, but its precise role was not conclusively mapped.

**Controls verified:** Defender real-time protection, all three firewall profiles, disabled SMBv1 and required SMB signing. The Wazuh agent was observed Active. A timestamp-disable procedure was provided; device-specific local completion evidence was not retained.

**Verification:** the later scanner PDF no longer contained the timestamp finding. On November 2, SMB 139/445, RDP 3389 and WinRM 5985 were filtered/no-response from Kali; TCP 5357 remained reachable and an HTTP request returned 503. This is limited-access evidence, not proof of authentication enforcement.

**Result:** the later scan had zero high/medium/low findings and ten informational entries. That does not establish that the device is vulnerability-free. Review of the necessity and intended access to TCP 5357 remains recommended.

[Baseline PDF](reports/Windows_11_BEFORE_OpenVAS.pdf) · [Retest PDF](reports/Windows_11_AFTER_OpenVAS.pdf)

## Phase 4 — Supplementary security audits

### 4.1 Lynis — local Fedora hardening audit

Lynis completed **262 checks**, produced a hardening index of **67/100**, one warning and 38 suggestions. The promiscuous-interface warning was recorded; it may relate to network monitoring, but the cause was not independently established. SELinux and firewall controls were observed. The score is a configuration audit indicator, not a measured risk percentage.

### 4.2 Nikto — Apache configuration review

Nikto recorded **8,277 requests**, zero scanner errors and ten observations (some overlapping). The assessment identified missing response headers such as X-Content-Type-Options, CSP, Referrer-Policy and Permissions-Policy, as well as the default Apache file and a version-based warning. HSTS is relevant when HTTPS is deployed; the Fedora service was tested over HTTP. The default file was subsequently blocked as documented in Phase 3.

### 4.3 testssl.sh — Wazuh HTTPS posture

The TLS audit observed TLS 1.2 and 1.3, no SSLv2/3 or TLS 1.0/1.1, no NULL/export/DES/3DES cipher classes, and Secure/HttpOnly cookie flags. CBC cipher support and missing HSTS remained. Certificate trust and comprehensive CVE validation were outside the specific test.

## Phase 5 — Retesting and final results

![Completed scan tasks](screenshots/openvas_four_tasks_complete.png)

### 5.1 Quantitative comparison

The following counts use all QoD levels and exclude informational/log records. These are scanner observations, not proven exploits.

| Target | Before H/M/L | After H/M/L | Before total | After total | Change |
| --- | ---: | ---: | ---: | ---: | ---: |
| Windows Server 2022 | 0/0/2 | 0/0/1 | 2 | 1 | -1 |
| Fedora 44 | 1/3/2 | 1/2/0 | 6 | 3 | -3 |
| Ubuntu Wazuh | 3/4/6 | 2/4/3 | 13 | 9 | -4 |
| Windows 11 | 0/0/2 | 0/0/0 | 2 | 0 | -2 |
| **Total** | **4/7/12** | **3/6/4** | **23** | **13** | **-10** |

**43.5% fewer non-log scanner findings** (10 divided by 23). This does not mean overall security risk decreased by 43.5%.

### 5.2 Why the report filter mattered

The default OpenVAS task view at a restrictive QoD threshold displayed 0.0 (Log) after the changes. Lowering the QoD filter on Ubuntu revealed 39 records: 2 high, 4 medium, 3 low and 30 informational. Several SSH observations had QoD 30–50%. This demonstrated why severity, confidence, vendor backports and the selected report filter must be checked before reporting that a system is secure.

![Ubuntu low-QoD findings](screenshots/openvas_ubuntu_low_qod_findings.png)

![Ubuntu informational scan records](screenshots/openvas_ubuntu_low_qod_logs.png)

### 5.3 Final evidence and unresolved issues

The strongest demonstrated improvements were the closed Wazuh enrollment port with agent transport retained, the disabled Apache TRACE method, the later restricted default-file access, weak SSH MAC removal, and reduced timestamp exposure. Three high and six medium scanner findings remained. Vendor-specific SSH patch validation, Ubuntu package/journal integrity, appropriate header/cipher policies and an independently verified recovery plan remain open.

## Phase 6 — Documentation and operational handover

The final submission contained a system inventory, security assessment, vulnerability assessment, test narrative, presentation and supporting evidence. For this portfolio, the original scan PDFs and selected screenshots are retained, alongside a technical implementation reference and evidence inventory. The older interim documents recorded missing raw PDF exports; these were subsequently supplied in the final submission.

Recommended maintenance includes reviewing monitoring and agent health daily, reviewing patches and vulnerabilities weekly, preserving VM backups before changes, reviewing network/service access monthly, and documenting recovery testing. These are recommended practices, not completed recurring schedules.

## Evidence library

- [All ten original screenshots and eight PDF report links](docs/evidence.md)
- [Assessment methodology and timing](docs/methodology.md)
- [Technical implementation and validation reference](docs/technical-implementation.md)
- [Wazuh monitoring, hardening and recovery case study](https://github.com/AhmedElsayed-Ai/Wazuh-SIEM-Security-Monitoring-Lab)

## Skills demonstrated and professional relevance

This project demonstrates service inventory, Windows/Linux administration, VMware, network troubleshooting, vulnerability triage, system hardening, web/TLS assessment, centralized monitoring infrastructure, independent validation, technical documentation and communicating residual risk. The workflow is transferable to IT infrastructure, application support, security operations support and junior cybersecurity roles.

## Configuration excerpts and verification scripts

The following files supplement the original reports and screenshots. Configuration excerpts reflect documented lab settings. The standalone scripts were assembled for the portfolio after the project; they are not original standalone scripts or newly executed tests. The historical outcomes remain supported by the project evidence, not by the existence of these scripts. Configuration excerpts are not complete deployment files.

| File | Provenance |
| --- | --- |
| [Apache TRACE configuration](configs/apache/99-disable-trace.conf) | Documented configuration excerpt |
| [Linux TCP timestamp configuration](configs/linux/99-disable-tcp-timestamps.conf) | Documented configuration excerpt |
| [Fedora verification commands](scripts/fedora-verify.sh) | Assembled from the original documented command checklist |
| [Windows security review](scripts/windows-security-review.ps1) | Reconstructed read-only review; exact original transcript unavailable |

## Scope and evidence limitations

The project did not demonstrate successful host compromise, credential attacks, privilege escalation, persistence, denial of service, exfiltration or production SOC work. No completed backup restoration or continuous monitoring effectiveness was independently established. Four PDF portfolio copies remove a scanner-probe password marker; other report copies retain their source bytes. Course instructions and raw credentials are excluded.

## Published evidence index

[View every published PDF and PNG, with file sizes and integrity hashes](docs/published-evidence-index.md). The index links directly to the retained evidence files.

## Languages, tools and evidence status

**Languages and file formats:** PowerShell, Bash, Apache configuration, Linux sysctl, Mermaid, Markdown.

Eight OpenVAS PDF publication copies and ten PNG screenshots are indexed. Configuration excerpts reflect documented changes; standalone review scripts were assembled later. No new live scans or endpoint tests were run during the portfolio review.
