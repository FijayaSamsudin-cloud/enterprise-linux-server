# Enterprise Linux Server — Baseline Assessment

## 1. Server Information

- Operating System: Ubuntu 24.04.4 LTS
- Kernel: Linux 6.17.0-1017-aws
- Architecture: x86-64
- Virtualization: Amazon EC2
- Instance Type: t3.micro

## 2. System Resources

- CPU: 2 vCPU
- Memory: 911 MiB
- Disk: 8 GB

## 3. Network Configuration

- Interface: ens5
- Private IP: 172.31.39.195
- CIDR: /20
- Default Gateway: 172.31.32.1
- DNS: 172.31.0.2

## 4. Running Services

- SSH: Running
- Firewall: Inactive
- Nginx: Not installed/configured yet

## 5. Users and Groups

- Primary User: ubuntu
- UID: 1000
- Sudo Access: Yes

## 6. Listening Ports

- SSH: TCP/22

## 7. Initial Security Status

- UFW: Inactive

## 8. Notes

This document represents the initial state of the server
before security hardening and service configuration.