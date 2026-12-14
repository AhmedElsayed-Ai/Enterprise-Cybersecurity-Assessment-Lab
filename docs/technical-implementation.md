# Technical implementation and validation

**Ahmed Elsayed | IT3B academic lab | October 22 – November 1, 2026**

## Environment and scope

Five virtual machines in a VMware NAT training network: four authorized targets and one Kali Linux assessment workstation. NAT was observed, but complete network isolation was not independently verified. All assessments were limited to student-controlled systems.

| System | Role | Observed service footprint after changes |
| --- | --- | --- |
| Windows Server 2022 | Windows management and monitored endpoint | TCP 5985 (HTTPAPI/WinRM) |
| Fedora 44 | Apache, SSH and Zeek network monitoring | TCP 22, 80 |
| Ubuntu 24.04 LTS | Wazuh manager, indexer, dashboard and Filebeat | TCP 22, 443, 1514; 1515 closed |
| Windows 11 | Monitored client endpoint | TCP 5357 (HTTPAPI) |
| Kali Linux | Authorized assessment workstation | Not an assessment target |

## Assessment workflow

1. Inventory hosts and identify externally observable services with Nmap.
2. Run baseline Greenbone/OpenVAS assessments and review severity and Quality of Detection (QoD).
3. Apply host-specific defensive changes and document local configuration.
4. Verify service behavior from the assessment workstation and perform follow-up scans.
5. Compare results, distinguish confirmed remediation from low-confidence scanner hypotheses, and record remaining risks.

## Windows Server 2022

- Verified Windows Firewall, Defender antivirus and real-time protection; WinRM Basic authentication and unencrypted transport were disabled in the observed configuration.
- Required SMB signing and disabled TCP timestamps; the latter was verified locally.
- Confirmed Wazuh agent connectivity in manager-side evidence.
- Unauthenticated WinRM request returned HTTP 401 with Negotiate. This verifies the tested request, not a comprehensive authentication assessment.
- TCP timestamp disclosure (CVSS 2.6) was absent from the retest. One other low finding remained.
- Active Directory, DNS and IIS installation were not established in this project.

## Fedora 44

- Observed SSH and Apache web services, firewalld and enforcing SELinux.
- Zeek 6.0.4 monitoring service was shown active/enabled earlier in the lab; independent packet or log export is not included.
- Removed broad temporary firewall port exposure; disabled Apache TRACE and TCP timestamps and blocked ICMP timestamp requests.
- Independent HTTP testing returned 405 for TRACE. Nmap and Nikto no longer listed TRACE among allowed methods.
- A later access-control check returned 403 for the previously exposed default Apache file; this occurred after the two scanner reports.
- Residual work: review Apache package patches, security headers and the Lynis promiscuous-interface warning. No causal attribution of that warning to Zeek is established.

## Ubuntu / Wazuh

- Verified the manager's service footprint and active Windows agents.
- Disabled enrollment after endpoint onboarding while retaining agent transport; confirmed TCP 1515 closed and TCP 1514 open.
- Removed weak SSH MAC variants and applied TCP/ICMP timestamp hardening. Remote validation found the weak MAC variants absent and no replies to three ICMP timestamp requests.
- The high-confidence unauthenticated enrollment finding (CVSS 7.5, QoD 99%) disappeared in the retest.
- An unauthenticated dashboard API request returned HTTP 401.
- Package database and journal integrity issues remained unresolved; old event-data restoration was not verified.
- See the companion [Wazuh case study](https://github.com/AhmedElsayed-Ai/Wazuh-SIEM-Security-Monitoring-Lab).

## Windows 11

- Verified all three Windows Firewall profiles, Defender protection, disabled SMB1 and required SMB signing in the observed configuration.
- Manager-side evidence showed the endpoint agent Active at the captured time.
- TCP timestamp disclosure was absent from the follow-up report. Local command-success evidence for this remediation is not retained.
- HTTPAPI returned HTTP 503; no authentication conclusion is drawn from this response.
- Zero high/medium/low findings in this scan does not establish that the system is free of vulnerabilities.

## Supplementary tool results

| Tool | Observed result | Interpretation |
| --- | --- | --- |
| Lynis | 262 tests; hardening index 67/100; one warning; 38 suggestions | Host configuration review, not a vulnerability count |
| Nikto | 8,277 requests; zero scanner errors; 10 observations | Web configuration review, including overlapping observations |
| testssl.sh | TLS 1.2/1.3 offered; SSLv2/3 and TLS 1.0/1.1 absent; secure and HttpOnly cookie observed | CBC cipher support and missing HSTS remained; exhaustive certificate trust and CVE evaluation not established |

## Evidence and limitations

The eight linked PDF reports are the final exported scan evidence. The project includes non-destructive validation, not confirmed exploitation, privilege escalation, credential attacks, persistence or exfiltration. A backup and restore cycle was recommended but not verified. See the [project overview](../README.md) for before/after counts and screenshots.
