# SSH Hardening

## 1. Objective

Melakukan hardening terhadap layanan SSH pada Ubuntu Server untuk mengurangi risiko akses tidak sah dan memperkuat keamanan remote administration.

Hardening dilakukan dengan membatasi metode autentikasi, menonaktifkan akses root secara langsung, membatasi percobaan autentikasi, dan menonaktifkan X11 forwarding.

---

## 2. Initial Condition

Sebelum hardening, konfigurasi efektif SSH diperiksa menggunakan perintah:

    sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|x11forwarding)'

Konfigurasi awal yang ditemukan:

    port 22
    maxauthtries 6
    permitrootlogin without-password
    pubkeyauthentication yes
    passwordauthentication no
    x11forwarding yes

SSH berjalan pada TCP port 22 dan digunakan sebagai mekanisme remote administration pada server Ubuntu EC2.

---

## 3. Security Risks

Beberapa konfigurasi awal masih dapat diperketat:

- Root login masih memiliki konfigurasi `without-password`.
- Jumlah percobaan autentikasi maksimum masih 6 kali.
- X11 forwarding masih aktif.
- Konfigurasi SSH perlu dipisahkan ke file hardening agar perubahan lebih terstruktur dan mudah dikelola.

---

## 4. Configuration Backup

Sebelum melakukan perubahan, konfigurasi SSH utama dicadangkan menggunakan:

    sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.bak

File backup:

    /etc/ssh/sshd_config.bak

Backup dilakukan untuk menyediakan titik pemulihan apabila terjadi kesalahan konfigurasi selama proses hardening.

---

## 5. Hardening Configuration

Konfigurasi hardening dibuat pada file:

    /etc/ssh/sshd_config.d/99-hardening.conf

Isi konfigurasi:

    PermitRootLogin no
    PasswordAuthentication no
    PubkeyAuthentication yes
    MaxAuthTries 3
    X11Forwarding no

### Penjelasan Konfigurasi

| Configuration | Value | Purpose |
|---|---|---|
| `PermitRootLogin` | `no` | Mencegah login langsung sebagai root |
| `PasswordAuthentication` | `no` | Menonaktifkan autentikasi menggunakan password |
| `PubkeyAuthentication` | `yes` | Mempertahankan autentikasi menggunakan SSH public key |
| `MaxAuthTries` | `3` | Membatasi percobaan autentikasi |
| `X11Forwarding` | `no` | Menonaktifkan X11 forwarding yang tidak diperlukan |

Konfigurasi dibuat pada file drop-in `99-hardening.conf` agar pengaturan hardening dapat dikelola secara terpisah dari konfigurasi utama OpenSSH.

---

## 6. Configuration Validation

Sebelum konfigurasi diterapkan, syntax konfigurasi SSH diperiksa menggunakan:

    sudo sshd -t

Perintah tersebut tidak menghasilkan pesan error sehingga konfigurasi dinyatakan valid.

Selanjutnya, konfigurasi efektif SSH diperiksa menggunakan:

    sudo sshd -T | grep -E '^(port|permitrootlogin|passwordauthentication|pubkeyauthentication|maxauthtries|x11forwarding)'

Hasil validasi:

    port 22
    maxauthtries 3
    permitrootlogin no
    pubkeyauthentication yes
    passwordauthentication no
    x11forwarding no

Hasil tersebut menunjukkan bahwa konfigurasi hardening telah diterapkan sesuai dengan security policy yang direncanakan.

---

## 7. Applying Configuration

Setelah konfigurasi dinyatakan valid, SSH service di-reload menggunakan:

    sudo systemctl reload ssh

Status service kemudian diperiksa menggunakan:

    sudo systemctl status ssh --no-pager

Hasil pemeriksaan menunjukkan bahwa SSH tetap berada dalam kondisi:

    Active: active (running)

Proses reload juga berhasil dengan status:

    status=0/SUCCESS

Hal ini menunjukkan bahwa perubahan konfigurasi berhasil diterapkan tanpa menghentikan layanan SSH.

---

## 8. Operational Testing

Setelah konfigurasi hardening diterapkan, dilakukan pengujian koneksi SSH baru dari komputer administrator menggunakan private key:

    ssh -i belajar.pem ubuntu@<PUBLIC_IP>

Koneksi berhasil dilakukan dan server menampilkan login banner Ubuntu 24.04.4 LTS.

Session SSH kemudian diverifikasi menggunakan:

    who

Hasil pengujian menunjukkan bahwa session SSH baru berhasil dibuat.

Koneksi TCP ke SSH juga diperiksa menggunakan:

    ss -tnp | grep ':22'

Hasil pengujian menunjukkan koneksi `ESTAB` pada TCP port 22.

Pengujian ini membuktikan bahwa hardening SSH tidak mengganggu akses remote administrator yang menggunakan public key authentication.

---

## 9. Security Result

| Security Control | Status |
|---|---|
| Root login disabled | ✅ |
| Password authentication disabled | ✅ |
| Public key authentication enabled | ✅ |
| Maximum authentication attempts reduced to 3 | ✅ |
| X11 forwarding disabled | ✅ |
| SSH configuration syntax validated | ✅ |
| SSH service remains active | ✅ |
| New SSH connection tested successfully | ✅ |

---

## 10. Evidence

Evidence implementasi SSH Hardening disimpan pada direktori:

    assets/screenshots/

Evidence yang digunakan:

- `ssh-hardening-config.png` — bukti konfigurasi hardening SSH.
- `ssh-hardening-service.png` — bukti validasi dan status service SSH setelah reload.
- `ssh-hardening-test.png` — bukti pengujian koneksi SSH baru menggunakan public key.

---

## 11. Lessons Learned

Implementasi SSH hardening menunjukkan bahwa perubahan konfigurasi keamanan pada server harus dilakukan secara bertahap dan selalu melalui proses validasi.

Beberapa hal penting yang diperoleh:

1. Konfigurasi SSH sebaiknya dibuatkan backup sebelum perubahan.
2. File drop-in pada `/etc/ssh/sshd_config.d/` dapat digunakan untuk memisahkan konfigurasi hardening.
3. `sshd -t` digunakan untuk memastikan syntax konfigurasi valid sebelum reload.
4. `sshd -T` digunakan untuk melihat konfigurasi SSH yang efektif.
5. `systemctl reload ssh` dapat digunakan untuk menerapkan perubahan tanpa menghentikan service SSH.
6. Perubahan security configuration harus selalu diuji menggunakan koneksi baru.
7. Public key authentication dapat digunakan sebagai metode autentikasi yang lebih aman dibandingkan password authentication untuk remote administration.
8. Menonaktifkan root login secara langsung membantu mengurangi risiko penyalahgunaan akun privileged.

---

## 12. Conclusion

SSH pada Ubuntu Server telah berhasil diperkuat dengan menerapkan beberapa security control utama.

Akses root secara langsung dinonaktifkan, password authentication tetap dinonaktifkan, public key authentication dipertahankan sebagai metode autentikasi, jumlah percobaan autentikasi dikurangi menjadi tiga kali, dan X11 forwarding dinonaktifkan.

Konfigurasi telah divalidasi menggunakan `sshd -t`, konfigurasi efektif diverifikasi menggunakan `sshd -T`, kemudian perubahan diterapkan menggunakan reload service.

Pengujian koneksi SSH baru juga berhasil dilakukan menggunakan public key authentication.

Dengan demikian, konfigurasi SSH hardening telah berhasil diterapkan tanpa mengganggu akses remote administrator.