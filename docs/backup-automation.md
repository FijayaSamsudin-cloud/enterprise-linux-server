# Backup Automation

## 1. Overview

This document describes the backup automation implemented for the Enterprise Linux Server project.

The backup mechanism is implemented using a Bash script that creates a compressed archive containing important project files and selected server configuration files.

The purpose of this automation is to provide a simple and repeatable method for creating a recoverable backup of the server's application configuration and infrastructure documentation.

---

## 2. Objectives

The backup automation has the following objectives:

- Create server backups using Bash automation.
- Preserve important project documentation.
- Preserve server automation scripts.
- Preserve important Nginx configuration.
- Preserve SSH configuration.
- Preserve UFW firewall configuration.
- Compress backup data into a `.tar.gz` archive.
- Automatically generate timestamped backup filenames.
- Verify that the generated archive is valid.
- Prevent backup archives from being committed to Git.

---

## 3. Backup Architecture

The backup process follows this flow:

```text
                    Enterprise Linux Server
                              |
                              v
                    scripts/backup.sh
                              |
                              v
                    Collect Backup Data
                              |
              +---------------+---------------+
              |               |               |
              v               v               v
          Project          Nginx            Security
          Files            Config           Config
              |               |               |
              |               |        +------+------+
              |               |        |             |
              v               v        v             v
          README.md       /etc/nginx  SSH           UFW
          .gitignore                  config        config
          docs/
          scripts/
              \               |        /             /
               \              |       /             /
                +-------------+------+-------------+
                              |
                              v
                       tar + gzip archive
                              |
                              v
              backups/enterprise-linux-server-
                       YYYYMMDD-HHMMSS.tar.gz
                              |
                              v
                       Archive Validation
```

---

## 4. Backup Components

The backup script collects the following data.

### 4.1 Project Documentation

The following project documentation is included:

```text
README.md
.gitignore
docs/
```

This preserves the project's main documentation and operational records.

---

### 4.2 Automation Scripts

The following directory is included:

```text
scripts/
```

This preserves the Bash automation used by the project, including:

```text
scripts/
├── backup.sh
├── server-check.sh
├── nginx-check.sh
└── variable-demo.sh
```

---

### 4.3 Nginx Configuration

The complete Nginx configuration directory is included:

```text
/etc/nginx/
```

This allows important web server configuration to be preserved for future recovery or reconstruction.

The backup includes configuration such as:

```text
/etc/nginx/nginx.conf
/etc/nginx/conf.d/
/etc/nginx/sites-available/
/etc/nginx/sites-enabled/
/etc/nginx/modules-enabled/
```

---

### 4.4 SSH Configuration

The SSH daemon configuration is included:

```text
/etc/ssh/sshd_config
```

This is important because SSH is the primary remote administration mechanism for the server.

---

### 4.5 UFW Configuration

The UFW configuration directory is included:

```text
/etc/ufw/
```

This preserves the firewall configuration and rules used to protect the server.

---

## 5. Backup Script

The backup automation is implemented in:

```text
scripts/backup.sh
```

The script uses Bash strict mode:

```bash
set -euo pipefail
```

This helps prevent unexpected script behavior by:

- stopping execution when a command fails;
- treating unset variables as errors;
- detecting failures inside pipelines.

---

## 6. Backup Directory

Backup archives are stored in:

```text
/opt/enterprise-linux-server/backups
```

The directory is created automatically by the script:

```bash
mkdir -p "$BACKUP_DIR"
```

This means the backup process does not require the directory to exist beforehand.

---

## 7. Timestamped Backup Files

Each backup receives a timestamp-based filename.

The timestamp is generated using:

```bash
TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
```

The resulting filename follows this format:

```text
enterprise-linux-server-YYYYMMDD-HHMMSS.tar.gz
```

For example:

```text
enterprise-linux-server-20260817-120904.tar.gz
```

Using timestamps prevents new backups from overwriting previous backup archives.

---

## 8. Backup Creation

The backup archive is created using `tar` with gzip compression:

```bash
sudo tar -czf "$BACKUP_FILE" \
    -C "$PROJECT_DIR" \
    README.md \
    .gitignore \
    docs \
    scripts \
    -C / \
    etc/nginx \
    etc/ssh/sshd_config \
    etc/ufw
```

The options used are:

| Option | Purpose |
|---|---|
| `-c` | Create a new archive |
| `-z` | Compress using gzip |
| `-f` | Specify the output archive file |

The resulting archive uses the `.tar.gz` format.

---

## 9. Backup Validation

After the archive is created, the script validates the archive using:

```bash
sudo tar -tzf "$BACKUP_FILE" >/dev/null
```

If the archive can be successfully read, the script reports:

```text
Backup archive: VALID
```

If the archive cannot be read, the script reports:

```text
Backup archive: INVALID
```

and terminates with an error.

This provides a basic integrity check immediately after backup creation.

---

## 10. Backup Execution

The backup script can be executed manually from the project directory:

```bash
./scripts/backup.sh
```

Example execution:

```text
======================================
 Enterprise Linux Server Backup
======================================

=== BACKUP DIRECTORY ===
/opt/enterprise-linux-server/backups

=== CREATING BACKUP ===

=== VERIFYING BACKUP ===
Backup archive: VALID

=== BACKUP INFORMATION ===
-rw-r--r-- 1 root root 30K Aug 17 12:09 /opt/enterprise-linux-server/backups/enterprise-linux-server-20260817-120904.tar.gz

======================================
 Backup completed successfully
======================================
```

The successful execution confirms that the backup archive was created and successfully validated.

---

## 11. Backup Verification

The generated archive was inspected using:

```bash
sudo tar -tzf backups/enterprise-linux-server-20260817-120904.tar.gz
```

The archive contained the project documentation:

```text
README.md
.gitignore
docs/
docs/access-control.md
docs/current-state.md
docs/nginx-hardening.md
docs/firewall-hardening.md
docs/baseline.md
docs/ssh-hardening.md
docs/system-update.md
```

The archive also contained the automation scripts:

```text
scripts/
scripts/backup.sh
scripts/server-check.sh
scripts/variable-demo.sh
scripts/nginx-check.sh
```

The Nginx, SSH, and UFW configurations were also successfully included:

```text
etc/nginx/
etc/ssh/sshd_config
etc/ufw/
```

---

## 12. Backup Integrity Test

The archive was successfully tested using:

```bash
sudo tar -tzf backups/enterprise-linux-server-20260817-120904.tar.gz >/dev/null
```

The command completed successfully.

This confirms that the generated archive can be read by `tar` and is structurally valid.

---

## 13. Git Protection

Backup archives are not stored in the Git repository.

The backup directory is excluded through `.gitignore`:

```gitignore
backups/
```

This prevents large or potentially sensitive backup archives from being accidentally committed to GitHub.

The repository therefore contains:

```text
scripts/backup.sh
```

but does not contain:

```text
backups/*.tar.gz
```

This separation is intentional.

The Git repository stores the automation logic, while generated backup artifacts remain on the server.

---

## 14. Repository Structure

After implementing backup automation, the relevant repository structure is:

```text
enterprise-linux-server/
├── .gitignore
├── README.md
├── assets/
│   └── screenshots/
├── docs/
│   ├── access-control.md
│   ├── backup-automation.md
│   ├── baseline.md
│   ├── current-state.md
│   ├── firewall-hardening.md
│   ├── nginx-hardening.md
│   ├── ssh-hardening.md
│   └── system-update.md
└── scripts/
    ├── backup.sh
    ├── nginx-check.sh
    ├── server-check.sh
    └── variable-demo.sh
```

Generated backup files are stored outside Git tracking:

```text
backups/
└── enterprise-linux-server-YYYYMMDD-HHMMSS.tar.gz
```

---

## 15. Security Considerations

The backup mechanism currently stores server configuration information locally on the EC2 instance.

Some configuration files may contain security-sensitive information or infrastructure details.

Therefore:

- Backup archives must not be committed to Git.
- Backup archives should have appropriate filesystem permissions.
- Backup storage should be protected from unauthorized access.
- Backup files should eventually be stored separately from the primary server.
- Production implementations should consider encrypted backup storage.
- Backup retention should be defined.
- Backup restoration should be tested periodically.

The current implementation is intended as a learning and infrastructure automation foundation.

---

## 16. Current Backup Strategy

The current strategy is:

```text
Source Server
     |
     v
Bash Backup Script
     |
     v
Compressed TAR.GZ
     |
     v
Local Backup Directory
```

Current backup location:

```text
/opt/enterprise-linux-server/backups/
```

Current backup method:

```text
tar + gzip
```

Current validation method:

```text
tar archive listing
```

Current backup storage:

```text
Local EC2 filesystem
```

---

## 17. Current Limitations

The current backup implementation provides basic local backup functionality but is not yet a complete production-grade backup system.

Current limitations include:

1. Backups are stored on the same EC2 instance as the source data.
2. There is no automated retention policy.
3. There is no remote backup destination.
4. Backup encryption has not yet been implemented.
5. Backup scheduling has not yet been implemented.
6. Automated restoration testing has not yet been implemented.
7. There is no monitoring or alerting for backup failures.

These limitations are intentionally documented as future improvement areas.

---

## 18. Future Improvements

The backup system can be extended with additional infrastructure automation.

Planned improvements include:

### Remote Backup

Store backups in Amazon S3:

```text
EC2
 |
 v
backup.sh
 |
 v
tar.gz
 |
 v
Amazon S3
```

---

### Backup Encryption

Future backups should support encryption to protect configuration data at rest.

Possible architecture:

```text
Server
   |
   v
Create Backup
   |
   v
Encrypt Backup
   |
   v
Upload to Secure Storage
```

---

### Retention Policy

Old backups should eventually be removed automatically according to a defined retention policy.

Example:

```text
Daily backups
    |
    +-- Keep 7 days
    |
    +-- Delete older backups
```

---

### Cron Scheduling

The backup script can eventually be executed automatically using cron.

Example target:

```text
Every day at 02:00
        |
        v
backup.sh
        |
        v
Create backup
        |
        v
Validate backup
```

---

### Monitoring

Backup success and failure should eventually be integrated with server monitoring.

Example:

```text
Backup Script
     |
     +---- Success ---> Log success
     |
     +---- Failure ---> Log error
                         |
                         v
                    Alert system
```

---

## 19. Operational Procedure

The current manual backup procedure is:

### Step 1 — Navigate to the project

```bash
cd /opt/enterprise-linux-server
```

### Step 2 — Execute the backup

```bash
./scripts/backup.sh
```

### Step 3 — Verify the backup

List the generated archives:

```bash
sudo ls -lh backups/
```

### Step 4 — Inspect the archive

```bash
sudo tar -tzf backups/<backup-file>.tar.gz
```

### Step 5 — Verify Git status

```bash
git status
```

The backup directory should remain ignored by Git.

---

## 20. Verification Results

The backup automation was successfully tested.

| Test | Result |
|---|---|
| Bash syntax check | Passed |
| Script executable permission | Passed |
| Backup directory creation | Passed |
| Backup archive creation | Passed |
| Gzip compression | Passed |
| Archive validation | Passed |
| Project documentation included | Passed |
| Automation scripts included | Passed |
| Nginx configuration included | Passed |
| SSH configuration included | Passed |
| UFW configuration included | Passed |
| Backup directory excluded from Git | Passed |

---

## 21. Conclusion

The Enterprise Linux Server project now includes a functional Bash-based backup automation mechanism.

The implementation can:

- collect important project files;
- collect important server configuration;
- create compressed backup archives;
- generate timestamped filenames;
- validate generated archives;
- keep generated backup files outside Git tracking.

The backup system establishes an important foundation for future infrastructure automation.

The next stage can extend this implementation toward:

```text
Local Backup
     |
     v
Scheduled Backup
     |
     v
Remote Backup
     |
     v
Encrypted Backup
     |
     v
Retention Management
     |
     v
Monitoring & Alerting
```

This progression will move the project from basic Linux administration toward more realistic Cloud Engineering, DevOps, and infrastructure operations practices.
