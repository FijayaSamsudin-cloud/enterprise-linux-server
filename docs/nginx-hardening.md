# Nginx Hardening

## 1. Tujuan

Dokumentasi ini berisi proses instalasi, konfigurasi, pengujian, dan hardening Nginx pada Ubuntu Server 24.04 LTS yang berjalan pada AWS EC2.

Hardening dilakukan untuk meningkatkan keamanan web server dengan menerapkan beberapa kontrol keamanan, yaitu:

- Instalasi dan konfigurasi Nginx
- Pembatasan protokol TLS
- Penyembunyian versi Nginx
- HTTP Security Headers
- Verifikasi service dan listening port
- Pengujian akses HTTP
- Logging Nginx
- Log rotation menggunakan logrotate
- Backup konfigurasi sebelum perubahan

---

## 2. Environment

Server yang digunakan:

- OS: Ubuntu Server 24.04 LTS
- Platform: AWS EC2
- Web Server: Nginx 1.24.0
- Firewall: UFW
- Log Management: logrotate
- SSH: OpenSSH
- Repository: `enterprise-linux-server`

Informasi kernel setelah proses system update:

    7.0.0-1010-aws

Status reboot:

    NO REBOOT REQUIRED

---

## 3. Instalasi Nginx

Nginx diinstal menggunakan package manager APT.

Perintah instalasi:

    sudo apt install nginx -y

Setelah proses instalasi selesai dilakukan pemeriksaan versi Nginx:

    nginx -v

Hasil:

    nginx version: nginx/1.24.0 (Ubuntu)

Service Nginx berhasil berjalan dengan status:

    Active: active (running)

Nginx juga telah dikonfigurasi agar aktif secara otomatis ketika sistem melakukan boot.

Status service:

    Loaded: loaded (/usr/lib/systemd/system/nginx.service; enabled; preset: enabled)
    Active: active (running)

Bukti:

`assets/screenshots/nginx-service.png`

---

## 4. Verifikasi Listening Port

Setelah Nginx aktif, dilakukan pemeriksaan port yang digunakan oleh Nginx:

    sudo ss -tulpn | grep nginx

Hasil menunjukkan bahwa Nginx mendengarkan koneksi pada port HTTP 80:

    tcp   LISTEN 0 511 0.0.0.0:80  0.0.0.0:*  users:(("nginx",...))
    tcp   LISTEN 0 511 [::]:80     [::]:*     users:(("nginx",...))

Hal ini menunjukkan bahwa Nginx telah berhasil membuka port 80 untuk layanan HTTP.

---

## 5. Konfigurasi Firewall

Firewall UFW sebelumnya menggunakan prinsip default deny terhadap koneksi masuk:

    Default: deny (incoming), allow (outgoing)

Karena Nginx menggunakan HTTP pada port 80, dibuat rule untuk mengizinkan koneksi HTTP:

    sudo ufw allow 80/tcp

Kemudian dilakukan verifikasi:

    sudo ufw status numbered

Hasil:

    [ 1] 22/tcp                     ALLOW IN    Anywhere
    [ 2] 80/tcp                     ALLOW IN    Anywhere
    [ 3] 22/tcp (v6)                ALLOW IN    Anywhere (v6)
    [ 4] 80/tcp (v6)                ALLOW IN    Anywhere (v6)

Port SSH 22 tetap digunakan untuk administrasi server, sedangkan port 80 digunakan untuk layanan web.

---

## 6. Pengujian Akses HTTP

Pengujian dilakukan dari komputer client menggunakan PowerShell:

    powershell -Command "Test-NetConnection 47.130.2.159 -Port 80"

Hasil pengujian:

    TcpTestSucceeded : True

Hasil tersebut menunjukkan bahwa port 80 pada server dapat diakses dari sisi client.

Bukti:

`assets/screenshots/nginx-web-test.png`

---

## 7. Backup Konfigurasi Nginx

Sebelum melakukan perubahan konfigurasi, dibuat backup terhadap direktori konfigurasi Nginx.

Perintah:

    sudo cp -a /etc/nginx /etc/nginx.backup.$(date +%Y%m%d-%H%M%S)

Backup berhasil dibuat, contohnya:

    /etc/nginx.backup.20260816-041032

Backup ini digunakan sebagai mekanisme recovery apabila terjadi kesalahan konfigurasi selama proses hardening.

---

## 8. Pemeriksaan Konfigurasi Awal

Sebelum melakukan hardening, konfigurasi Nginx diperiksa menggunakan:

    sudo nginx -t

Hasil:

    nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
    nginx: configuration file /etc/nginx/nginx.conf test is successful

Konfigurasi awal menggunakan:

    ssl_protocols TLSv1 TLSv1.1 TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;

Konfigurasi default tersebut masih mengizinkan TLS 1.0 dan TLS 1.1 sehingga perlu diperketat.

---

## 9. Nginx Security Hardening

### 9.1 Menonaktifkan Informasi Versi Nginx

Informasi versi server dapat membantu attacker melakukan fingerprinting terhadap service yang digunakan.

Oleh karena itu konfigurasi:

    server_tokens off;

diterapkan untuk menyembunyikan versi Nginx dari response HTTP.

Konfigurasi tersebut ditempatkan pada konfigurasi Nginx sehingga berlaku secara global.

Verifikasi:

    sudo nginx -T 2>/dev/null | grep -E 'server_tokens|ssl_protocols|ssl_prefer_server_ciphers|add_header'

Hasil:

    server_tokens off;

Dengan konfigurasi tersebut, response HTTP tidak lagi menampilkan nomor versi Nginx.

---

### 9.2 Pembatasan TLS Protocol

Konfigurasi awal Nginx masih memiliki:

    ssl_protocols TLSv1 TLSv1.1 TLSv1.2 TLSv1.3;

TLS 1.0 dan TLS 1.1 merupakan protokol lama yang sebaiknya tidak digunakan pada konfigurasi server modern.

Konfigurasi kemudian diperketat menjadi:

    ssl_protocols TLSv1.2 TLSv1.3;

Konfigurasi cipher preference tetap menggunakan:

    ssl_prefer_server_ciphers on;

Hasil konfigurasi setelah hardening:

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;

Catatan:

Konfigurasi TLS ini berada pada level HTTP configuration dan akan digunakan ketika Nginx dikonfigurasi untuk layanan HTTPS.

Saat tahap ini server masih menggunakan HTTP pada port 80 sehingga belum terdapat listener HTTPS pada port 443.

---

## 10. HTTP Security Headers

Security headers ditambahkan untuk memberikan perlindungan tambahan pada browser client.

File konfigurasi yang digunakan:

    /etc/nginx/conf.d/99-security-headers.conf

Security headers yang diterapkan:

    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

### X-Content-Type-Options

Header:

    X-Content-Type-Options: nosniff

Digunakan untuk mencegah browser melakukan MIME type sniffing terhadap resource yang dikirim oleh server.

### X-Frame-Options

Header:

    X-Frame-Options: SAMEORIGIN

Digunakan untuk membatasi halaman agar hanya dapat ditampilkan dalam frame dari origin yang sama.

Konfigurasi ini membantu mengurangi risiko clickjacking.

### Referrer-Policy

Header:

    Referrer-Policy: strict-origin-when-cross-origin

Digunakan untuk mengontrol informasi referrer yang dikirim browser ketika melakukan request.

---

## 11. Validasi Konfigurasi Nginx

Setiap perubahan konfigurasi selalu diuji menggunakan:

    sudo nginx -t

Hasil validasi:

    nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
    nginx: configuration file /etc/nginx/nginx.conf test is successful

Setelah konfigurasi dinyatakan valid, dilakukan reload terhadap Nginx:

    sudo systemctl reload nginx

Status service kemudian diperiksa:

    sudo systemctl status nginx --no-pager

Hasil:

    Active: active (running)

Reload berhasil dilakukan tanpa menghentikan service Nginx.

---

## 12. Verifikasi Security Headers

Security headers diverifikasi menggunakan:

    curl -I http://localhost

Response yang diperoleh:

    HTTP/1.1 200 OK
    Server: nginx
    Content-Type: text/html
    X-Content-Type-Options: nosniff
    X-Frame-Options: SAMEORIGIN
    Referrer-Policy: strict-origin-when-cross-origin

Hasil tersebut menunjukkan bahwa security headers telah berhasil diterapkan.

Bukti:

`assets/screenshots/nginx-hardening-config.png`

---

## 13. Verifikasi Konfigurasi Aktif

Konfigurasi aktif Nginx diperiksa menggunakan:

    sudo nginx -T 2>/dev/null | grep -E 'server_tokens|ssl_protocols|ssl_prefer_server_ciphers|add_header'

Hasil:

    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_prefer_server_ciphers on;
    server_tokens off;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

Hal tersebut menunjukkan bahwa konfigurasi hardening telah dimuat oleh Nginx.

---

## 14. Logging Nginx

Logging digunakan untuk mencatat aktivitas request HTTP dan error pada Nginx.

Konfigurasi logging yang digunakan:

    error_log /var/log/nginx/error.log;
    access_log /var/log/nginx/access.log;

File log yang tersedia:

    /var/log/nginx/access.log
    /var/log/nginx/error.log

Pemeriksaan file log:

    sudo ls -lh /var/log/nginx/

Hasil menunjukkan:

    access.log
    error.log

---

## 15. Permission File Log

Permission file log diperiksa menggunakan:

    sudo stat -c '%A %U:%G %n' /var/log/nginx/access.log /var/log/nginx/error.log

Hasil:

    -rw-r----- www-data:adm /var/log/nginx/access.log
    -rw-r----- www-data:adm /var/log/nginx/error.log

Permission tersebut menunjukkan:

- Owner: `www-data`
- Group: `adm`
- Permission: `640`

Dengan permission `640`, owner memiliki read/write, group memiliki read, dan user lain tidak memiliki akses.

Hal ini membantu membatasi akses terhadap file log.

Bukti:

`assets/screenshots/nginx-access-log.png`

`assets/screenshots/nginx-error-log.png`

---

## 16. Verifikasi Access Log

Access log digunakan untuk mencatat request yang diterima oleh Nginx.

Contoh entry:

    ::1 - - [16/Aug/2026:04:33:41 +0000] "GET / HTTP/1.1" 200 615 "-" "curl/8.5.0"

Entry tersebut menunjukkan bahwa:

- Client melakukan request HTTP GET.
- Resource yang diminta adalah `/`.
- HTTP version yang digunakan adalah HTTP/1.1.
- Server memberikan HTTP status `200`.
- Request berasal dari client `curl`.

Hal ini menunjukkan bahwa logging request berjalan dengan baik.

---

## 17. Verifikasi Error Log

Error log diperiksa menggunakan:

    sudo tail -n 10 /var/log/nginx/error.log

Pada saat pengujian tidak terdapat error konfigurasi maupun error runtime yang signifikan.

Contoh entry:

    2026/08/16 03:55:12 [notice] 1550#1550: using inherited sockets from "5;6;"

Entry tersebut merupakan pesan notice dari Nginx dan bukan indikasi kegagalan service.

---

## 18. Log Rotation

Untuk mencegah file log berkembang tanpa batas, Nginx menggunakan `logrotate`.

Konfigurasi logrotate Nginx berada pada:

    /etc/logrotate.d/nginx

Isi konfigurasi menggunakan:

    /var/log/nginx/*.log {
            daily
            missingok
            rotate 14
            compress
            delaycompress
            notifempty
            create 0640 www-data adm
            sharedscripts
            prerotate
                    if [ -d /etc/logrotate.d/httpd-prerotate ]; then \
                            run-parts /etc/logrotate.d/httpd-prerotate; \
                    fi \
            endscript
            postrotate
                    invoke-rc.d nginx rotate >/dev/null 2>&1
            endscript
    }

Konfigurasi tersebut memiliki beberapa fungsi penting:

- `daily` melakukan rotasi secara harian.
- `rotate 14` menyimpan maksimal 14 file hasil rotasi.
- `compress` melakukan kompresi terhadap log lama.
- `delaycompress` menunda kompresi satu periode rotasi.
- `missingok` mencegah error apabila file log tidak ditemukan.
- `notifempty` tidak melakukan rotasi terhadap file log kosong.
- `create 0640 www-data adm` membuat file log baru dengan permission dan ownership yang sesuai.
- `sharedscripts` memastikan script hanya dijalankan sekali untuk seluruh log.
- `postrotate` memberi tahu Nginx untuk membuka kembali file log setelah rotasi.

---

## 19. Logrotate Timer

Ubuntu menggunakan systemd timer untuk menjalankan logrotate secara otomatis.

Status timer diperiksa menggunakan:

    systemctl status logrotate.timer --no-pager

Hasil:

    Active: active (waiting)

Timer berikutnya:

    logrotate.timer
    logrotate.service

Jadwal normal dijalankan setiap hari.

Hal ini memastikan proses log rotation dapat berjalan otomatis tanpa membutuhkan eksekusi manual administrator.

---

## 20. Dry Run Logrotate

Sebelum melakukan rotasi sebenarnya, dilakukan simulasi menggunakan:

    sudo logrotate -d /etc/logrotate.d/nginx

Hasil menunjukkan:

    rotating pattern: /var/log/nginx/*.log after 1 days (14 rotations)

Kemudian logrotate mengevaluasi file:

    /var/log/nginx/access.log
    /var/log/nginx/error.log

Pada saat simulasi, logrotate menyatakan bahwa log belum perlu dirotasi karena waktu rotasi terakhir masih berada dalam periode yang sama.

Dry run digunakan untuk memastikan konfigurasi logrotate dapat dibaca dan diproses tanpa melakukan perubahan terhadap file log.

---

## 21. Pengujian Log Rotation

Untuk menguji mekanisme rotasi secara langsung, dibuat beberapa request ke Nginx:

    for i in {1..5}; do
        curl -s -o /dev/null http://localhost
    done

Request tersebut menghasilkan entry baru pada:

    /var/log/nginx/access.log

Kemudian dilakukan force rotation:

    sudo logrotate -f /etc/logrotate.d/nginx

Setelah proses rotasi, struktur log berubah menjadi:

    access.log
    access.log.1
    error.log
    error.log.1

File aktif dibuat kembali dengan ukuran awal:

    access.log 0 bytes
    error.log 0 bytes

Sedangkan log sebelumnya dipindahkan menjadi:

    access.log.1
    error.log.1

Hal tersebut membuktikan bahwa proses log rotation berjalan dengan benar.

---

## 22. Verifikasi Setelah Log Rotation

Setelah rotasi, dilakukan request tambahan:

    for i in {1..3}; do
        curl -s -o /dev/null http://localhost
    done

Kemudian dilakukan pemeriksaan:

    sudo tail -n 5 /var/log/nginx/access.log

Log aktif kembali berisi request baru.

Contoh:

    ::1 - - [16/Aug/2026:04:33:41 +0000] "GET / HTTP/1.1" 200 615 "-" "curl/8.5.0"

Sementara log sebelumnya tetap berada pada:

    /var/log/nginx/access.log.1

Hal ini menunjukkan bahwa setelah rotasi Nginx tetap dapat menulis request baru ke file log aktif.

Bukti:

`assets/screenshots/nginx-logrotate-test.png`

---

## 23. Status Nginx Setelah Hardening

Setelah seluruh konfigurasi diterapkan, dilakukan pemeriksaan akhir:

    sudo systemctl status nginx --no-pager

Hasil:

    Active: active (running)

Tidak terdapat error saat proses reload konfigurasi.

Port yang digunakan:

    0.0.0.0:80
    [::]:80

Firewall:

    22/tcp ALLOW IN
    80/tcp ALLOW IN

---

## 24. Security Controls yang Diterapkan

| Control | Implementasi | Status |
|---|---|---|
| Firewall | UFW | Aktif |
| HTTP Access | Port 80 | Aktif |
| SSH Access | Port 22 | Aktif |
| Server Version Hiding | `server_tokens off` | Aktif |
| TLS Hardening | TLS 1.2 dan TLS 1.3 | Diterapkan |
| Security Headers | X-Content-Type-Options | Aktif |
| Security Headers | X-Frame-Options | Aktif |
| Security Headers | Referrer-Policy | Aktif |
| Access Logging | `access.log` | Aktif |
| Error Logging | `error.log` | Aktif |
| Log Rotation | logrotate | Aktif |
| Automatic Log Rotation | systemd timer | Aktif |
| Configuration Backup | `/etc/nginx.backup.*` | Tersedia |

---

## 25. Evidence

Screenshot yang digunakan sebagai bukti implementasi:

- `assets/screenshots/nginx-service.png`
- `assets/screenshots/nginx-web-test.png`
- `assets/screenshots/nginx-hardening-config.png`
- `assets/screenshots/nginx-access-log.png`
- `assets/screenshots/nginx-error-log.png`
- `assets/screenshots/nginx-logrotate-test.png`

---

## 26. Kesimpulan

Nginx pada Ubuntu Server 24.04 LTS telah berhasil diinstal dan dikonfigurasi sebagai web server.

Proses hardening telah mencakup penyembunyian informasi versi Nginx, pembatasan protokol TLS menjadi TLS 1.2 dan TLS 1.3, penerapan HTTP security headers, konfigurasi logging, serta penerapan log rotation.

Firewall UFW juga telah dikonfigurasi untuk mengizinkan koneksi HTTP pada port 80 dan SSH pada port 22.

Hasil pengujian menunjukkan bahwa:

1. Nginx berjalan dengan status `active (running)`.
2. Port 80 dapat diakses dari client.
3. Konfigurasi Nginx berhasil melewati `nginx -t`.
4. Security headers berhasil muncul pada HTTP response.
5. Logging access dan error berjalan.
6. Log file menggunakan permission `640` dengan ownership `www-data:adm`.
7. Logrotate berhasil melakukan rotasi file log.
8. Setelah rotasi, Nginx tetap dapat menulis request baru ke log aktif.
9. Konfigurasi Nginx memiliki backup sebelum dilakukan perubahan.

Dengan demikian, konfigurasi Nginx pada server telah menerapkan baseline hardening dasar yang sesuai untuk lingkungan server Linux dan dapat digunakan sebagai bagian dari Enterprise Linux Server Hardening Lab.