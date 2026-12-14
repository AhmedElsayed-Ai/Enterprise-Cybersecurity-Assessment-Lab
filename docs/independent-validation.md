# Independent validation and operational handover

**IT3B academic security assessment | November 1–2, 2026**

This evidence register is derived from the 14 supplied original test logs and the final assessment package (four Word reports, one 12-slide presentation and its evidence inventory). It supplements the eight original OpenVAS exports already represented by public privacy-reviewed PDFs. Results are scoped to the four student-controlled targets. No successful unauthorized compromise is claimed.

## Validation matrix

| ID | Target / control | Observed result | Source log | Interpretation |
| --- | --- | --- | --- | --- |
| V01 | Windows Server 2022 management | TCP 5985 open; unauthenticated request HTTP 401 with Negotiate | server2022-test.txt; server2022-unauth-test.txt | Authentication required for this request; no successful remoting test |
| V02 | Fedora Apache methods | OPTIONS, HEAD, GET, POST; TRACE absent | fedora-test.txt; nikto-fedora.txt | Corroborates TRACE hardening; not an exhaustive web security test |
| V03 | Fedora default documentation | HTTP 200 before; HTTP 403 after | fedora-readme-before.txt; fedora-readme-after.txt | Specific resource access restriction verified; later than earlier OpenVAS retest |
| V04 | Ubuntu Wazuh transport | TCP 1514 open, 1515 closed; TCP 22 and 443 open | ubuntu-test.txt | Port reachability consistent with agent/enrollment separation |
| V05 | Wazuh dashboard API | HTTP 401 with authentication-required JSON | ubuntu-auth-test.txt | Unauthenticated request rejected; no comprehensive authorization test |
| V06 | Wazuh HTTPS | TLS 1.2/1.3 offered; SSLv2/v3 and TLS 1.0/1.1 not offered | testssl-ubuntu-20261101-200910.log | Protocol check; CBC and absent HSTS remain review items |
| V07 | Windows 11 exposure | 139, 445, 3389, 5985 filtered; 5357 open | windows11-access-test.txt | Filtered means no response observed, not proof of permanently disabled services |
| V08 | Windows 11 HTTPAPI | HTTP 503 Service Unavailable | windows11-http-test.txt; windows11-test.txt | Service reachable but request unsuccessful; application identity/root cause not confirmed |
| V09 | Fedora host audit | 262 tests, hardening index 67 | lynis-fedora.txt | Point-in-time tool score, not measured business risk |
| V10 | Wazuh TLS tooling | Earlier logfile contained completed scan followed by non-empty output-file error; separately dated run completed | testssl-ubuntu.log; testssl-ubuntu-20261101-200910.log | Tool output collision distinguished from endpoint failure |

See [structured test register](../evidence/validation-results.csv) and [selected original output excerpts](../evidence/selected-validation-output.txt). These are curated observations, not raw unmodified transcripts. All 14 log filenames are represented in the matrix; sensitive headers, identifiers and unnecessary internal data are omitted.

## Operational priorities

- **Immediate:** preserve independent backups and investigate Ubuntu package metadata / journal integrity before updates; verify recovery of retained historical index data separately from service availability.
- **Next:** review low-QoD version observations against vendor patch status; constrain remote management and discovery to approved sources; evaluate Fedora header and Wazuh TLS policy gaps.
- **Acceptance:** retest intended service reachability, agent connection, application access and scanner findings with matching filters; record outstanding issues and rollback readiness.

These are proposed handover actions, not completed fixes. The final submission's earlier statements that raw scanner exports were missing describe its packaging stage; the separately supplied eight PDF exports now fill that evidence gap. The original PDF set in the standalone archive matches the eight PDFs in the supporting-documents archive byte-for-byte. Four existing public PDF copies are redacted, not replaced with unreviewed originals. Eight log files in the TAR archive duplicate the final test ZIP. No course assignment instructions, raw secrets or duplicate archives are published.
