# Enterprise Linux Server — Current State Assessment

## 1. Server Information

- Operating System: Ubuntu 24.04.4 LTS
- Kernel: Linux 7.0.0-1010-aws
- Architecture: x86-64
- Virtualization: Amazon EC2
- Instance Type: t3.micro

## 2. System Resources

- CPU: 2 vCPU
- Memory: approximately 909 MiB
- Swap: Not configured
- Root Filesystem: 6.8 GB
- Root Filesystem Usage: 40%

## 3. Network Configuration

- Interface: ens5
- Private IP: 172.31.39.195
- CIDR: /20
- Default Gateway: 172.31.32.1
- DNS Server: 172.31.0.2
- DNS Domain: ap-southeast-1.compute.internal

## 4. Service Health

The server currently has no failed systemd services.

### Important Active Services

- SSH: Active
- Nginx: Active
- Cron: Active
- Chrony: Active
- rsyslog: Active
- Amazon SSM Agent: Active
- systemd-networkd: Active
- systemd-resolved: Active

## 5. Listening Ports

The following TCP services are currently listening:

| Port | Protocol | Service | Purpose |
|---|---|---|---|
| 22 | TCP | SSH | Remote administration |
| 80 | TCP | Nginx | HTTP web service |

Local system services also use DNS and NTP-related UDP/TCP sockets.

## 6. Firewall Status

UFW is currently active.

Firewall policy:

- Incoming: Deny
- Outgoing: Allow
- Routed: Disabled
- Logging: Enabled (low)

Allowed inbound services:

- TCP/22 — SSH
- TCP/80 — HTTP

The firewall is implemented through the iptables-nft backend.

Current filter policies:

- INPUT: DROP
- FORWARD: DROP
- OUTPUT: ACCEPT

## 7. Nginx Status

Nginx is installed and currently running.

Nginx listens on:

- IPv4: 0.0.0.0:80
- IPv6: [::]:80

Nginx access and error logging are enabled and log rotation has been tested.

## 8. Git Repository Status

The server contains a working copy of the project repository:

`/opt/enterprise-linux-server`

Git remote:

`https://github.com/FijayaSamsudin-cloud/enterprise-linux-server.git`

Current branch:

`main`

Repository status:

- Working tree: Clean
- Local branch synchronized with `origin/main`

Current commit:

`6d623b7 — docs: add nginx hardening documentation`

## 9. Ownership

The project directory is owned by:

- User: ubuntu
- Group: ubuntu

This allows the `ubuntu` user to operate the Git working copy without requiring root privileges.

## 10. Security State

The server has completed several hardening activities, including:

- SSH hardening
- Firewall configuration
- Access control configuration
- Nginx hardening
- Nginx logging
- Log rotation
- System update
- Post-reboot verification

Current verification shows:

- No failed systemd services
- UFW active
- SSH active
- Nginx active
- SSH and HTTP ports explicitly allowed
- Git working tree clean

## 11. Assessment

The server has progressed from its initial baseline configuration toward a hardened Linux web server environment.

The current state provides a foundation for the next stage of the project, including automation, backup, scheduled tasks, and further infrastructure improvements.

## 12. Next Improvements

Planned improvements include:

- Bash automation
- Backup automation
- Cron-based scheduling
- Configuration management
- Infrastructure automation
- Cloud infrastructure integration
