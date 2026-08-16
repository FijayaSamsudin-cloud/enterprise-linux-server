# System Update & Maintenance

## 1. Objective

Melakukan maintenance dan security update pada Ubuntu Server untuk memastikan sistem menggunakan package terbaru yang tersedia dari repository Ubuntu.

Tahap ini bertujuan untuk:

- Memperbarui package sistem.
- Mendapatkan security update dan bug fixes.
- Mengidentifikasi kebutuhan reboot setelah update.
- Memastikan kernel terbaru digunakan setelah reboot.
- Memastikan security configuration sebelumnya tetap aktif setelah reboot.

---

## 2. Initial Assessment

Sebelum melakukan upgrade package, repository package diperbarui menggunakan:

    sudo apt update

Hasil pemeriksaan menunjukkan terdapat 17 package yang dapat diperbarui.

Daftar package yang tersedia untuk upgrade diperiksa menggunakan:

    apt list --upgradable

Selain itu, versi kernel yang sedang berjalan diperiksa menggunakan:

    uname -r

Kernel sebelum reboot:

    6.17.0-1017-aws

Status kebutuhan reboot juga diperiksa menggunakan:

    test -f /var/run/reboot-required && echo "REBOOT REQUIRED" || echo "NO REBOOT REQUIRED"

Hasil pemeriksaan:

    REBOOT REQUIRED

Hal ini menunjukkan bahwa setelah package upgrade selesai, sistem memerlukan reboot agar kernel terbaru dapat digunakan.

---

## 3. Security Status Assessment

Status security update Ubuntu diperiksa menggunakan:

    ubuntu-security-status

Sistem menunjukkan bahwa package yang berasal dari repository Ubuntu Main/Restricted masih menerima security patching hingga tahun 2029.

Server tidak terhubung dengan Ubuntu Pro subscription.

Pemeriksaan ini dilakukan sebagai bagian dari assessment terhadap kondisi patching server sebelum maintenance.

---

## 4. Package Upgrade

Package yang tersedia kemudian diperbarui menggunakan:

    sudo apt upgrade

Hasil upgrade:

    17 upgraded
    0 newly installed
    0 to remove
    0 not upgraded

Package yang diperbarui mencakup beberapa komponen sistem seperti:

- `iproute2`
- `fwupd`
- `krb5`
- `plymouth`
- `multipath-tools`
- `apport`

Proses upgrade juga menghasilkan kernel terbaru:

    7.0.0-1010-aws

Namun kernel tersebut belum digunakan karena sistem masih menjalankan kernel sebelumnya:

    6.17.0-1017-aws

Output package manager menunjukkan:

    Pending kernel upgrade!

Oleh karena itu diperlukan reboot untuk memuat kernel terbaru.

---

## 5. Reboot Requirement

Setelah package upgrade selesai, sistem kembali diperiksa:

    test -f /var/run/reboot-required && echo "REBOOT REQUIRED" || echo "NO REBOOT REQUIRED"

Hasil:

    REBOOT REQUIRED

Versi kernel yang sedang berjalan:

    uname -r

Hasil:

    6.17.0-1017-aws

Hal ini menunjukkan bahwa kernel terbaru belum aktif dan server perlu melakukan reboot.

---

## 6. System Reboot

Server kemudian direboot untuk menerapkan kernel terbaru.

Setelah server kembali online, versi kernel diperiksa kembali menggunakan:

    uname -r

Hasil:

    7.0.0-1010-aws

Hasil tersebut menunjukkan bahwa server telah berhasil menggunakan kernel terbaru.

Status reboot requirement kemudian diperiksa:

    test -f /var/run/reboot-required && echo "REBOOT REQUIRED" || echo "NO REBOOT REQUIRED"

Hasil:

    NO REBOOT REQUIRED

Dengan demikian, proses maintenance dan reboot telah berhasil diselesaikan.

---

## 7. Post-Reboot Security Verification

Setelah reboot, security configuration yang sebelumnya diterapkan diverifikasi kembali.

### Firewall

Status UFW diperiksa menggunakan:

    sudo ufw status verbose

Hasil:

    Status: active
    Logging: on (low)
    Default: deny (incoming), allow (outgoing), disabled (routed)

Rule SSH:

    22/tcp                     ALLOW IN    Anywhere
    22/tcp (v6)                ALLOW IN    Anywhere (v6)

Firewall tetap aktif setelah reboot.

---

### SSH Hardening

Konfigurasi efektif SSH diperiksa menggunakan:

    sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|x11forwarding)'

Hasil:

    port 22
    maxauthtries 3
    permitrootlogin no
    pubkeyauthentication yes
    passwordauthentication no
    x11forwarding no

Hasil tersebut menunjukkan bahwa konfigurasi SSH hardening tetap diterapkan setelah reboot.

---

### SSH Service

Status SSH diperiksa menggunakan:

    sudo systemctl status ssh --no-pager

Hasil menunjukkan:

    Active: active (running)

SSH server juga berhasil melakukan listening pada:

    0.0.0.0:22
    [::]:22

Public key authentication berhasil digunakan untuk login kembali setelah reboot.

Log SSH menunjukkan:

    Accepted publickey for ubuntu

Hal tersebut membuktikan bahwa remote administration tetap dapat dilakukan setelah maintenance dan reboot.

---

## 8. Post-Reboot Verification Command

Seluruh kondisi utama server kemudian diverifikasi menggunakan serangkaian command:

    echo "=== KERNEL ==="
    uname -r

    echo "=== REBOOT FLAG ==="
    test -f /var/run/reboot-required && echo "REBOOT REQUIRED" || echo "NO REBOOT REQUIRED"

    echo "=== UFW ==="
    sudo ufw status verbose

    echo "=== SSH HARDENING ==="
    sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|x11forwarding)'

    echo "=== SSH SERVICE ==="
    sudo systemctl status ssh --no-pager

Hasil utama:

    === KERNEL ===
    7.0.0-1010-aws

    === REBOOT FLAG ===
    NO REBOOT REQUIRED

    === UFW ===
    Status: active

    === SSH HARDENING ===
    port 22
    maxauthtries 3
    permitrootlogin no
    pubkeyauthentication yes
    passwordauthentication no
    x11forwarding no

    === SSH SERVICE ===
    Active: active (running)

Seluruh security control yang telah diterapkan tetap aktif setelah reboot.

---

## 9. Security Result

| Security Control | Result |
|---|---|
| System packages updated | ✅ |
| Kernel updated | ✅ |
| Reboot completed | ✅ |
| Reboot requirement cleared | ✅ |
| UFW remains active | ✅ |
| Incoming traffic default deny | ✅ |
| SSH port 22 allowed | ✅ |
| Root login disabled | ✅ |
| Password authentication disabled | ✅ |
| Public key authentication enabled | ✅ |
| MaxAuthTries limited to 3 | ✅ |
| X11 forwarding disabled | ✅ |
| SSH service active | ✅ |
| SSH login tested after reboot | ✅ |

---

## 10. Evidence

Evidence implementasi System Update & Maintenance disimpan pada:

    assets/screenshots/

Evidence yang digunakan:

- `system-update-before.png` — bukti kondisi sistem dan package sebelum proses update.
- `system-hardening-post-reboot.png` — bukti kondisi kernel, UFW, SSH hardening, dan SSH service setelah reboot.

---

## 11. Lessons Learned

Implementasi system update menunjukkan bahwa security maintenance tidak hanya berkaitan dengan memperbarui package, tetapi juga memastikan perubahan benar-benar diterapkan dan tidak merusak security configuration yang telah dibuat sebelumnya.

Beberapa hal penting yang diperoleh:

1. `apt update` digunakan untuk memperbarui package index.
2. `apt list --upgradable` digunakan untuk melihat package yang tersedia untuk upgrade.
3. `apt upgrade` digunakan untuk memperbarui package yang telah tersedia.
4. File `/var/run/reboot-required` dapat digunakan untuk mengetahui apakah sistem memerlukan reboot.
5. Kernel baru tidak langsung digunakan sebelum sistem melakukan reboot.
6. Setelah reboot, versi kernel harus diverifikasi menggunakan `uname -r`.
7. Security configuration harus diverifikasi kembali setelah reboot.
8. Firewall dan SSH service harus dipastikan tetap aktif setelah maintenance.
9. Remote SSH access harus diuji kembali setelah reboot.
10. Maintenance server sebaiknya selalu diikuti dengan post-maintenance verification.

---

## 12. Conclusion

System Update & Maintenance pada Ubuntu Server telah berhasil dilakukan.

Sebanyak 17 package berhasil diperbarui dan kernel baru `7.0.0-1010-aws` berhasil diterapkan setelah reboot.

Setelah reboot, sistem tidak lagi membutuhkan restart tambahan dan seluruh security control sebelumnya tetap aktif.

UFW tetap aktif dengan default incoming policy `deny`, sedangkan SSH tetap menggunakan public key authentication dengan root login dan password authentication dinonaktifkan.

SSH service juga tetap berjalan dan koneksi administrator berhasil dilakukan menggunakan public key.

Dengan demikian, proses system maintenance telah berhasil dilakukan tanpa menghilangkan atau merusak konfigurasi keamanan yang telah diterapkan sebelumnya.