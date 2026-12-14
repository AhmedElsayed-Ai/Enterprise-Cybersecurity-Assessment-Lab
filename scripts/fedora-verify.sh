#!/usr/bin/env bash
# Ahmed Elsayed — IT3B academic lab
# Assembled for this portfolio from the documented verification checklist.
# Not an original standalone script or a newly executed test.
# Run only on the authorized Fedora lab VM. No configuration changes.

printf '\nApache configuration syntax:\n'
apachectl configtest
printf '\nLocal HTTP TRACE status (historical result: 405):\n'
curl -s -o /dev/null -w '%{http_code}\n' -X TRACE http://127.0.0.1/
printf '\nTCP timestamps (historical value: 0):\n'
sysctl net.ipv4.tcp_timestamps
printf '\nActive firewall zones:\n'
sudo firewall-cmd --get-active-zones
printf '\nConfigured ICMP blocks:\n'
sudo firewall-cmd --zone=FedoraWorkstation --list-icmp-blocks
