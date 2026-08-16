# Firewall Hardening — UFW

## 1. Objective

Melakukan hardening terhadap firewall pada Ubuntu Server menggunakan UFW (Uncomplicated Firewall) untuk membatasi akses jaringan yang masuk ke server dan hanya mengizinkan layanan yang diperlukan.

Firewall dikonfigurasi dengan prinsip default deny terhadap koneksi masuk dan default allow terhadap koneksi keluar. SSH pada TCP port 22 tetap diizinkan agar remote administration tetap dapat dilakukan setelah firewall diaktifkan.

---

## 2. Initial Condition

Sebelum hardening, status UFW diperiksa menggunakan:

    sudo ufw status verbose

    sudo ufw status numbered

Hasil pemeriksaan menunjukkan:

    Status: inactive

Hal tersebut menunjukkan bahwa UFW belum aktif pada kondisi awal server.

Karena server menggunakan SSH sebagai mekanisme remote administration, rule SSH harus dibuat terlebih dahulu sebelum firewall diaktifkan untuk mencegah kehilangan akses terhadap server.

---

## 3. Security Policy

Firewall dikonfigurasi menggunakan security policy berikut:

| Policy | Configuration |
|---|---|
| Default incoming | Deny |
| Default outgoing | Allow |
| SSH TCP/22 | Allow |
| IPv4 SSH | Allow |
| IPv6 SSH | Allow |
| Firewall logging | Low |

Prinsip yang digunakan adalah **default deny**, yaitu seluruh koneksi masuk akan ditolak kecuali terdapat rule yang secara eksplisit mengizinkannya.

---

## 4. SSH Allow Rule

Sebelum UFW diaktifkan, akses SSH pada TCP port 22 diizinkan menggunakan:

    sudo ufw allow 22/tcp

UFW menghasilkan:

    Rules updated
    Rules updated (v6)

Rule tersebut diperlukan agar administrator tetap dapat melakukan remote administration melalui SSH setelah firewall diaktifkan.

---

## 5. Default Firewall Policy

Default incoming policy diubah menjadi `deny` menggunakan:

    sudo ufw default deny incoming

Default outgoing policy diubah menjadi `allow` menggunakan:

    sudo ufw default allow outgoing

Konfigurasi tersebut menghasilkan security model:

    Incoming  -> DENY by default
    Outgoing  -> ALLOW by default

Pendekatan ini mengikuti prinsip least privilege pada network access, di mana koneksi masuk hanya diperbolehkan apabila terdapat kebutuhan yang jelas.

---

## 6. Firewall Activation

Setelah rule SSH dan default policy dikonfigurasi, UFW diaktifkan menggunakan:

    sudo ufw enable

UFW memberikan peringatan bahwa aktivasi firewall dapat mengganggu koneksi SSH yang sedang berjalan.

Karena rule TCP/22 telah dibuat sebelumnya, firewall dapat diaktifkan dengan aman.

Hasil aktivasi:

    Firewall is active and enabled on system startup

Hal tersebut menunjukkan bahwa UFW telah aktif dan dikonfigurasi untuk aktif secara otomatis ketika sistem melakukan boot.

---

## 7. Firewall Configuration Validation

Status firewall kemudian diperiksa menggunakan:

    sudo ufw status verbose

Hasil:

    Status: active
    Logging: on (low)
    Default: deny (incoming), allow (outgoing), disabled (routed)
    New profiles: skip

Rule yang aktif:

    To                         Action      From
    --                         ------      ----
    22/tcp                     ALLOW IN    Anywhere
    22/tcp (v6)                ALLOW IN    Anywhere (v6)

Rule tersebut menunjukkan bahwa hanya SSH pada TCP port 22 yang secara eksplisit diizinkan pada konfigurasi firewall saat ini.

Daftar rule juga diverifikasi menggunakan:

    sudo ufw status numbered

Hasil:

    [ 1] 22/tcp                     ALLOW IN    Anywhere
    [ 2] 22/tcp (v6)                ALLOW IN    Anywhere (v6)

---

## 8. Firewall Service Validation

Status systemd service UFW diperiksa menggunakan:

    sudo systemctl status ufw --no-pager

Hasil menunjukkan:

    Loaded: loaded (/usr/lib/systemd/system/ufw.service; enabled; preset: enabled)
    Active: active (exited)

Status `enabled` menunjukkan bahwa konfigurasi UFW akan diterapkan saat sistem melakukan boot.

Status `active (exited)` tidak menunjukkan error. UFW menerapkan firewall rules melalui system configuration dan tidak membutuhkan proses daemon yang terus berjalan seperti service jaringan pada umumnya.

Service juga menunjukkan:

    status=0/SUCCESS

yang menunjukkan bahwa proses startup UFW berhasil.

---

## 9. Kernel Firewall Validation

Konfigurasi firewall juga diverifikasi menggunakan:

    sudo ufw show raw | head -n 30

Hasil menunjukkan:

    Chain INPUT (policy DROP)

    Chain FORWARD (policy DROP)

    Chain OUTPUT (policy ACCEPT)

Hal tersebut membuktikan bahwa policy firewall yang diterapkan pada kernel sesuai dengan konfigurasi UFW:

    INPUT   -> DROP
    FORWARD -> DROP
    OUTPUT  -> ACCEPT

Dengan demikian, koneksi masuk dan forwarding akan ditolak secara default, sedangkan koneksi keluar diperbolehkan.

---

## 10. Connectivity Testing

Pengujian dilakukan dari komputer administrator menggunakan Windows PowerShell.

### 10.1 SSH Port 22

Koneksi ke TCP port 22 diuji menggunakan:

    Test-NetConnection 47.130.2.159 -Port 22

Hasil:

    TcpTestSucceeded : True

Hasil tersebut menunjukkan bahwa koneksi SSH tetap dapat dilakukan setelah UFW diaktifkan.

### 10.2 Unauthorized Port 80

Sebagai negative test, TCP port 80 diuji menggunakan:

    Test-NetConnection 47.130.2.159 -Port 80

Hasil:

    TcpTestSucceeded : False

Kegagalan koneksi TCP pada port 80 sesuai dengan security policy karena port tersebut tidak memiliki rule `ALLOW IN` pada UFW dan tidak terdapat service web yang berjalan pada server.

Hasil `TcpTestSucceeded : False` digunakan sebagai indikator utama negative test. Status ping tidak digunakan sebagai indikator utama karena ICMP dapat dipengaruhi oleh konfigurasi jaringan lain seperti AWS Security Group atau network path.

---

## 11. Security Testing Result

| Test | Expected Result | Actual Result | Status |
|---|---|---|---|
| SSH TCP/22 | Accessible | `TcpTestSucceeded: True` | PASS |
| TCP/80 | Not accessible | `TcpTestSucceeded: False` | PASS |
| Default incoming policy | Deny | `deny` | PASS |
| Default outgoing policy | Allow | `allow` | PASS |
| UFW status | Active | `active` | PASS |
| UFW startup | Enabled | `enabled` | PASS |
| Firewall logging | Enabled | `on (low)` | PASS |
| INPUT policy | DROP | DROP | PASS |
| FORWARD policy | DROP | DROP | PASS |
| OUTPUT policy | ACCEPT | ACCEPT | PASS |

---

## 12. Security Result

Setelah hardening diterapkan, server memiliki firewall dengan prinsip default deny terhadap koneksi masuk.

SSH pada TCP port 22 tetap dapat diakses oleh administrator sehingga remote administration tidak terganggu.

Port lain yang tidak memiliki rule allow tidak dapat diakses dari jaringan eksternal. Hal tersebut dibuktikan melalui negative testing terhadap TCP port 80.

Dengan konfigurasi tersebut, attack surface jaringan server menjadi lebih terbatas dibandingkan kondisi awal ketika UFW masih inactive.

---

## 13. Evidence

Evidence implementasi Firewall Hardening disimpan pada direktori:

    assets/screenshots/

Evidence yang digunakan:

- `firewall-hardening-config.png` — bukti status UFW, default policy, dan rule SSH.
- `firewall-hardening-test.png` — bukti pengujian konektivitas TCP/22 dan TCP/80 dari komputer administrator.

---

## 14. Lessons Learned

Implementasi UFW memberikan beberapa pembelajaran penting mengenai network security pada Linux server.

1. Firewall harus dikonfigurasi sebelum diaktifkan agar akses administrator tidak terputus.
2. Rule SSH harus dibuat terlebih dahulu sebelum menjalankan `ufw enable`.
3. Default deny incoming membantu mengurangi attack surface dengan menolak koneksi masuk yang tidak secara eksplisit diizinkan.
4. Default allow outgoing memungkinkan server melakukan komunikasi keluar yang diperlukan untuk operasi sistem.
5. `ufw status verbose` digunakan untuk melihat status firewall, logging, default policy, dan rules.
6. `ufw status numbered` digunakan untuk melihat rule firewall beserta nomor rule.
7. `systemctl status ufw` dapat digunakan untuk memverifikasi integrasi UFW dengan systemd.
8. `ufw show raw` dapat digunakan untuk melihat bagaimana policy UFW diterapkan pada firewall kernel.
9. Firewall configuration harus diuji menggunakan positive testing dan negative testing.
10. Positive testing memastikan layanan yang diperlukan tetap dapat diakses.
11. Negative testing memastikan layanan atau port yang tidak diizinkan tidak dapat diakses.
12. Konfigurasi firewall harus selalu mempertimbangkan security group atau network firewall pada lingkungan cloud seperti AWS.

---

## 15. Conclusion

Firewall pada Ubuntu Server telah berhasil diperkuat menggunakan UFW.

Konfigurasi menerapkan default deny terhadap koneksi masuk dan default allow terhadap koneksi keluar. SSH pada TCP port 22 tetap diizinkan untuk mempertahankan akses remote administrator.

UFW berhasil diaktifkan dan dikonfigurasi agar aktif pada system startup. Firewall logging juga telah diaktifkan pada level low.

Validasi melalui `ufw status verbose`, `ufw status numbered`, `systemctl status ufw`, dan `ufw show raw` menunjukkan bahwa konfigurasi firewall telah diterapkan sesuai security policy.

Pengujian dari komputer administrator menunjukkan bahwa TCP port 22 dapat diakses, sedangkan TCP port 80 tidak dapat diakses.

Dengan demikian, Firewall Hardening telah berhasil diterapkan dan memberikan kontrol akses jaringan yang lebih ketat terhadap Ubuntu Server.