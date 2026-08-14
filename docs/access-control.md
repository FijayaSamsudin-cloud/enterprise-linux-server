# Linux Access Control

## 1. Objective

Implement role-based access control pada server Linux menggunakan
Linux users, groups, ownership, standard permissions, setgid,
dan POSIX ACL.

Tujuan konfigurasi ini adalah menerapkan prinsip least privilege
sehingga setiap user hanya memiliki akses sesuai dengan kebutuhan
perannya.

## 2. Server Environment

- Operating System: Ubuntu 24.04.4 LTS
- Platform: Amazon EC2
- Architecture: x86-64
- Instance Type: t3.micro

## 3. Users

| User | Role |
|---|---|
| admin | System/Application Administrator |
| developer | Application Developer |
| tester | Application Tester |

## 4. Groups

| Group | Purpose |
|---|---|
| developers | Application development access |
| testers | Application testing access |
| sysadmin | System administration |
| config-admins | Configuration administration |

## 5. Application Directory

The application directory was created under:

```text
/opt/company-app/
├── app/
├── config/
├── logs/
└── scripts/