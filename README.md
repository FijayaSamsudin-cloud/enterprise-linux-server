# Enterprise Linux Server

Infrastructure project for Linux system administration, server hardening, automation, and operational monitoring.

## Project Overview

This project documents the development and operation of a hardened Linux web server running on Amazon EC2.

The project started from an initial Ubuntu Server baseline and progressively implemented system administration, access control, SSH hardening, firewall configuration, Nginx deployment, logging, system maintenance, and Bash automation.

The project is designed as a practical infrastructure project to develop foundational skills in:

- Linux System Administration
- Server Security Hardening
- Web Server Administration
- Bash Automation
- Git and GitHub
- Cloud Infrastructure
- Operational Monitoring

The project also establishes a foundation for future learning and implementation in Cloud Engineering, DevOps, Cloud Security, Infrastructure as Code, and DevSecOps.

---

## Environment

| Component | Configuration |
|---|---|
| Operating System | Ubuntu Server 24.04.4 LTS |
| Platform | Amazon EC2 |
| Instance Type | t3.micro |
| Architecture | x86-64 |
| CPU | 2 vCPU |
| Memory | ~909 MiB |
| Root Filesystem | ~6.8 GB |
| Web Server | Nginx |
| Firewall | UFW |
| Access | SSH |
| Automation | Bash |
| Version Control | Git / GitHub |

---

## Architecture

The current environment consists of a single Ubuntu EC2 instance providing SSH administration and an Nginx web service.

```text
                    Internet
                       |
                       v
              AWS Security Group
                 TCP 22 / 80
                       |
                       v
              +------------------+
              |   Ubuntu EC2     |
              |                  |
              |   UFW Firewall   |
              |       |          |
              |   +---v------+   |
              |   |  Nginx   |   |
              |   |   :80    |   |
              |   +----------+   |
              |                  |
              |   SSH :22        |
              |                  |
              |   Bash Scripts   |
              |                  |
              |   System Logs    |
              +------------------+
                       |
                       v
                  GitHub Repo
```

### Architecture Components

**AWS Security Group**

Controls inbound network access to the EC2 instance. The current environment allows TCP ports 22 and 80 at the infrastructure level.

**Ubuntu EC2**

Acts as the primary Linux server for the project.

**UFW Firewall**

Provides host-level firewall protection with a default-deny inbound policy.

**Nginx**

Provides the HTTP web service on TCP port 80.

**SSH**

Provides remote administrative access on TCP port 22.

**Bash Scripts**

Provide basic server and service health-check functionality.

**Git / GitHub**

Stores the project source code, documentation, evidence, and configuration history.

---

## Initial Baseline

The project began with an initial server assessment before security hardening and service configuration.

The initial state included:

- Ubuntu Server 24.04.4 LTS
- Amazon EC2 t3.micro
- SSH available for administration
- UFW initially inactive
- Nginx not yet installed or configured
- TCP/22 as the primary listening service
- `ubuntu` as the primary administrative user
- Sudo access available to the administrative user

The complete baseline assessment is documented in:

```text
docs/baseline.md
```

---

## Security Hardening

Several security and operational hardening activities have been implemented.

### SSH Hardening

SSH configuration was hardened to improve the security of remote administration.

Documentation and verification evidence are available in:

```text
docs/ssh-hardening.md
```

Evidence:

```text
assets/screenshots/ssh-hardening-config.png
assets/screenshots/ssh-hardening-service.png
assets/screenshots/ssh-hardening-test.png
```

### Firewall Hardening

UFW has been enabled with a default-deny inbound policy.

Current policy:

```text
Incoming: Deny
Outgoing: Allow
Routed: Disabled
Logging: Enabled (low)
```

Allowed inbound services:

```text
TCP/22  SSH
TCP/80  HTTP
```

The firewall is implemented through the iptables-nft backend.

Documentation:

```text
docs/firewall-hardening.md
```

Evidence:

```text
assets/screenshots/firewall-hardening-config.png
assets/screenshots/firewall-hardening-test.png
```

### Access Control

User, group, ownership, permissions, ACL, and related access-control mechanisms were configured and tested.

Documentation:

```text
docs/access-control.md
```

Evidence:

```text
assets/screenshots/access-control-acl.png
assets/screenshots/access-control-setgid.png
assets/screenshots/access-control-test.png
assets/screenshots/access-control-users.png
```

### System Update

System packages were updated and the system was verified after reboot.

Documentation:

```text
docs/system-update.md
```

Evidence:

```text
assets/screenshots/system-update-before.png
assets/screenshots/system-hardening-post-reboot.png
```

---

## Nginx Web Server

Nginx has been installed, configured, hardened, and verified as the web server for the project.

Current listening endpoints:

```text
IPv4: 0.0.0.0:80
IPv6: [::]:80
```

Nginx provides the HTTP service exposed through TCP port 80.

### Nginx Hardening

Nginx configuration has been hardened and documented.

Documentation:

```text
docs/nginx-hardening.md
```

Evidence:

```text
assets/screenshots/nginx-hardening-config.png
assets/screenshots/nginx-service.png
assets/screenshots/nginx-web-test.png
```

### Nginx Logging

Nginx access and error logging have been configured and verified.

Evidence:

```text
assets/screenshots/nginx-access-log.png
assets/screenshots/nginx-error-log.png
```

### Log Rotation

Nginx log rotation has been configured and tested.

Evidence:

```text
assets/screenshots/nginx-logrotate-test.png
```

---

## Firewall Configuration

The current host firewall configuration is:

```text
UFW Status: Active

Default:
  Incoming: Deny
  Outgoing: Allow
  Routed: Disabled

Allowed:
  22/tcp - SSH
  80/tcp - HTTP
```

The corresponding packet filtering backend is:

```text
iptables-nft
```

Current filter policies:

```text
INPUT   DROP
FORWARD DROP
OUTPUT  ACCEPT
```

This configuration reduces unnecessary inbound exposure while maintaining the services required by the project.

---

## Server Health Status

The current server state has been documented after the implementation of the main hardening and web-server configuration activities.

The current state assessment includes:

- Operating system information
- Kernel information
- CPU and memory resources
- Disk usage
- Network configuration
- Service health
- Listening ports
- Firewall status
- Nginx status
- Git repository status
- Security state

Documentation:

```text
docs/current-state.md
```

The current server verification shows:

```text
Failed systemd services: 0
UFW: Active
SSH: Active
Nginx: Active
TCP/22: Listening
TCP/80: Listening
Git working tree: Clean
```

---

## Bash Automation

Basic Bash scripts have been added to the repository to begin the automation stage of the project.

Current scripts:

```text
scripts/
├── nginx-check.sh
├── server-check.sh
└── variable-demo.sh
```

### server-check.sh

The `server-check.sh` script performs a basic operational assessment of the server.

It checks:

- Hostname
- Operating system
- Kernel version
- CPU count
- Memory usage
- Root filesystem usage
- Failed systemd services
- Listening network ports

Example execution:

```bash
./scripts/server-check.sh
```

### nginx-check.sh

The `nginx-check.sh` script checks whether the Nginx service is currently active.

Example:

```bash
./scripts/nginx-check.sh
```

Expected output when Nginx is running:

```text
Nginx is running
```

### variable-demo.sh

The `variable-demo.sh` script demonstrates basic Bash variable usage.

Example output:

```text
Server: enterprise-linux-server
Environment: production
```

---

## Documentation

Project documentation is stored inside the `docs/` directory.

Current documentation:

```text
docs/
├── access-control.md
├── baseline.md
├── current-state.md
├── firewall-hardening.md
├── nginx-hardening.md
├── ssh-hardening.md
└── system-update.md
```

### Documentation Purpose

| Document | Purpose |
|---|---|
| `baseline.md` | Records the initial server state |
| `current-state.md` | Records the current server condition |
| `access-control.md` | Documents access control and permissions |
| `firewall-hardening.md` | Documents UFW firewall configuration |
| `nginx-hardening.md` | Documents Nginx hardening |
| `ssh-hardening.md` | Documents SSH hardening |
| `system-update.md` | Documents system updates and verification |

---

## Evidence

Implementation and verification screenshots are stored under:

```text
assets/screenshots/
```

Current evidence includes:

```text
assets/screenshots/
├── access-control-acl.png
├── access-control-setgid.png
├── access-control-test.png
├── access-control-users.png
├── firewall-hardening-config.png
├── firewall-hardening-test.png
├── nginx-access-log.png
├── nginx-error-log.png
├── nginx-hardening-config.png
├── nginx-logrotate-test.png
├── nginx-service.png
├── nginx-web-test.png
├── ssh-hardening-config.png
├── ssh-hardening-service.png
├── ssh-hardening-test.png
├── system-hardening-post-reboot.png
└── system-update-before.png
```

These screenshots provide evidence of configuration, testing, service status, and verification activities performed during the project.

---

## Git Workflow

Git is used to track the development and configuration history of the project.

The repository is hosted on GitHub.

The project follows a basic workflow:

```text
Modify
   |
   v
Test
   |
   v
git status
   |
   v
git diff
   |
   v
git add
   |
   v
git diff --cached
   |
   v
git commit
   |
   v
git push
```

The working repository is maintained under:

```text
/opt/enterprise-linux-server
```

The primary branch is:

```text
main
```

---

## Repository Structure

```text
enterprise-linux-server/
├── README.md
├── .gitignore
│
├── assets/
│   └── screenshots/
│       ├── access-control-acl.png
│       ├── access-control-setgid.png
│       ├── access-control-test.png
│       ├── access-control-users.png
│       ├── firewall-hardening-config.png
│       ├── firewall-hardening-test.png
│       ├── nginx-access-log.png
│       ├── nginx-error-log.png
│       ├── nginx-hardening-config.png
│       ├── nginx-logrotate-test.png
│       ├── nginx-service.png
│       ├── nginx-web-test.png
│       ├── ssh-hardening-config.png
│       ├── ssh-hardening-service.png
│       ├── ssh-hardening-test.png
│       ├── system-hardening-post-reboot.png
│       └── system-update-before.png
│
├── docs/
│   ├── access-control.md
│   ├── baseline.md
│   ├── current-state.md
│   ├── firewall-hardening.md
│   ├── nginx-hardening.md
│   ├── ssh-hardening.md
│   └── system-update.md
│
└── scripts/
    ├── nginx-check.sh
    ├── server-check.sh
    └── variable-demo.sh
```

---

## Project Progress

### Completed

- [x] Initial Linux server baseline assessment
- [x] User and group management
- [x] Access control configuration
- [x] Permission configuration
- [x] SSH hardening
- [x] Firewall configuration using UFW
- [x] System update
- [x] Post-reboot verification
- [x] Nginx installation
- [x] Nginx deployment
- [x] Nginx hardening
- [x] Nginx access logging
- [x] Nginx error logging
- [x] Nginx log rotation
- [x] Current server state assessment
- [x] Basic Bash scripting
- [x] Basic server health-check script
- [x] Basic Nginx health-check script
- [x] Git repository workflow
- [x] Documentation and evidence collection

### Planned

- [ ] Backup automation
- [ ] Backup verification
- [ ] Cron-based scheduling
- [ ] Automated health checks
- [ ] Automation logging
- [ ] Troubleshooting runbook
- [ ] Improved Bash automation
- [ ] Configuration management
- [ ] Infrastructure automation
- [ ] Final Month 1 project assessment

---

## Project Goals

This project is intended to build practical infrastructure engineering experience through progressively more advanced implementation.

The project focuses on the following areas:

### Linux Administration

- Linux filesystem
- Users and groups
- Permissions
- Services
- Processes
- Logs
- System maintenance

### Security

- SSH hardening
- Firewall configuration
- Access control
- Service exposure reduction
- Secure server configuration

### Automation

- Bash scripting
- Server health checks
- Service monitoring
- Scheduled tasks
- Backup automation

### Cloud

- Amazon EC2
- Cloud networking
- Security Groups
- Cloud-based Linux administration

### Future Infrastructure Skills

The project will eventually provide a foundation for:

- Infrastructure as Code
- Terraform
- Ansible
- Docker
- Kubernetes
- CI/CD
- Observability
- DevSecOps
- Cloud Security

---

## Operational Principles

The project follows several operational principles:

1. **Document before and after states**

   Server changes should be documented so that the evolution of the infrastructure can be understood.

2. **Test configuration changes**

   Configuration changes should be verified after implementation.

3. **Minimize unnecessary exposure**

   Only services required by the project should be exposed through the firewall.

4. **Use version control**

   Configuration documentation and automation scripts should be tracked using Git.

5. **Keep evidence**

   Important configuration and verification activities should have supporting documentation or screenshots.

6. **Automate repetitive tasks**

   Repetitive operational checks should gradually be converted into Bash automation.

7. **Build progressively**

   The project will evolve from Linux administration toward more advanced cloud and infrastructure engineering practices.

---

## Current Project Status

**Month 1 Final Project — In Progress**

Current implementation has established a hardened Ubuntu EC2 web server with:

```text
Linux Server
     |
     +-- SSH Administration
     |
     +-- UFW Firewall
     |
     +-- Access Control
     |
     +-- Nginx Web Server
     |
     +-- Nginx Logging
     |
     +-- Log Rotation
     |
     +-- Bash Health Checks
     |
     +-- Git / GitHub Documentation
```

The next stage of development will focus on operational automation, including backup automation, scheduled tasks, health checks, and improved server operations.

---

## Repository

The project source code and documentation are maintained in the GitHub repository associated with this project.

```text
enterprise-linux-server
```

---

## Author

Infrastructure project developed as part of a practical Linux and Cloud Engineering learning journey.

**Focus:** Linux Administration, Cloud Engineering, DevOps, and Cloud Security.
