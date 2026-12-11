# Linux checklist (Ubuntu / Linux Mint / Debian)

Open a terminal (Ctrl+Alt+T). Use `sudo` for almost everything. Edit config files with
`sudo nano <file>` (Ctrl+O save, Ctrl+X exit). **Back up a config before editing it:**
`sudo cp file file.bak`.

## 1. Forensics
Do these first — see `forensics.md` in this folder.

## 2. Users and groups

```bash
getent passwd | awk -F: '$3 >= 1000 && $3 < 65534 {print $1}'   # human users
getent group sudo adm                                              # admins
awk -F: '$3 == 0 {print $1}' /etc/passwd                           # UID 0 = root! only 'root' should be here

sudo deluser --remove-home baduser        # remove unauthorized user
sudo gpasswd -d bob sudo                  # remove bob from sudo
sudo gpasswd -d bob adm
sudo usermod -aG sudo alice               # add authorized admin
sudo passwd alice                         # set password
sudo passwd -l root                       # lock root login
```

- Compare against the README: delete unlisted users, demote unlisted admins.
- Check **hidden users**: UID < 1000 with a real shell (`/bin/bash`) in `/etc/passwd`,
  or a second UID 0 account.
- Check `/etc/sudoers` and `/etc/sudoers.d/*` (use `sudo visudo`) for lines like
  `bob ALL=(ALL) NOPASSWD: ALL` or `%users ALL=...`.
- Empty passwords: `sudo awk -F: '$2 == "" {print $1}' /etc/shadow`
- Groups other than sudo can matter: `getent group` and look at `wheel`, `admin`, `docker`,
  `lxd`, `shadow`.
- Disable guest login (Ubuntu with LightDM): in `/etc/lightdm/lightdm.conf` add
  `allow-guest=false` under `[Seat:*]`. Also `greeter-hide-users=true`.

## 3. Password policy

**`/etc/login.defs`**
```
PASS_MAX_DAYS   60
PASS_MIN_DAYS   1
PASS_WARN_AGE   7
```
These only apply to new users — apply to existing ones too:
```bash
sudo chage -M 60 -m 1 -W 7 alice
```

**Password complexity** — install and configure pwquality:
```bash
sudo apt install libpam-pwquality
```
`/etc/security/pwquality.conf`:
```
minlen = 14
ucredit = -1
lcredit = -1
dcredit = -1
ocredit = -1
```
`/etc/pam.d/common-password` — make sure there's no `nullok` on the `pam_unix.so` line,
`pam_pwquality.so` (or `pam_cracklib.so`) is above it, and add `pam_pwhistory.so` for
password history, e.g.:
```
password requisite pam_pwquality.so retry=3
password requisite pam_pwhistory.so remember=24 use_authtok
password [success=1 default=ignore] pam_unix.so obscure use_authtok try_first_pass yescrypt
```
Also remove `nullok` from `/etc/pam.d/common-auth`.

**Account lockout** (Ubuntu 22.04+/Mint 21+ use `pam_faillock`):
`/etc/security/faillock.conf`:
```
deny = 5
unlock_time = 900
```
and in `/etc/pam.d/common-auth` the `pam_unix.so` block should end up like this:
```
auth requisite pam_faillock.so preauth
auth [success=2 default=ignore] pam_unix.so
auth [default=die] pam_faillock.so authfail
auth requisite pam_deny.so
auth required pam_permit.so
```
**Change `success=1` to `success=2`** on the `pam_unix.so` line. With `success=1`, a correct
password skips only the `authfail` line and lands on `pam_deny`, so **nobody can log in**.
Also add `account required pam_faillock.so` to `/etc/pam.d/common-account`.
**Be careful** — a typo in PAM can lock you out. Keep a root terminal (`sudo -i`) open
while you test with `su - alice` in another one.

## 4. Updates

```bash
sudo apt update && sudo apt upgrade -y     # start early, it's slow
```
- Software & Updates (GUI) → Updates tab: check for updates **Daily**, install security
  updates **automatically**; make sure security / updates sources are ticked.
- Or: `sudo apt install unattended-upgrades && sudo dpkg-reconfigure -plow unattended-upgrades`
- Check `/etc/apt/sources.list` and `/etc/apt/sources.list.d/` for weird repos.
- Update the specific apps the README names (Firefox etc.).
- If apt is locked: wait for the other update to finish rather than deleting lock files.

## 5. Firewall

```bash
sudo ufw enable
sudo ufw default deny incoming
sudo ufw allow ssh          # ONLY if SSH is a required service
sudo ufw status verbose
```

## 6. Services

```bash
systemctl list-units --type=service --state=running
sudo ss -tulpn                         # what is listening
sudo systemctl disable --now <service>
```
Disable/remove if not required: `apache2`, `nginx`, `vsftpd`/`pure-ftpd`/`proftpd`,
`telnetd`/`inetd`, `smbd`/`nmbd` (Samba), `nfs-server`, `snmpd`, `cups` (printing),
`avahi-daemon`, `rsync`, `postfix`, `bind9`, `xinetd`, `mysql`.

## 7. Prohibited software

```bash
apt list --installed | less
dpkg -l | grep -Ei 'nmap|wireshark|john|hydra|netcat|ncat|socat|aircrack|ophcrack|nikto|sqlmap|kismet|hashcat|zenmap|deluge|transmission|frostwire|minetest|freeciv|telnet'
sudo apt purge <package> -y
sudo apt autoremove -y
```
Also check snaps (`snap list`) and flatpaks (`flatpak list`), and `/opt`, `/usr/local/bin`
for tools installed by hand.

## 8. Prohibited files

```bash
sudo find /home /root /opt /srv /var/www /tmp -type f \( -iname '*.mp3' -o -iname '*.mp4' \
  -o -iname '*.wav' -o -iname '*.flac' -o -iname '*.ogg' -o -iname '*.avi' -o -iname '*.mkv' \
  -o -iname '*.mov' -o -iname '*.jpg' -o -iname '*.png' -o -iname '*.gif' \) 2>/dev/null
sudo grep -rIl -i 'password' /home 2>/dev/null     # plaintext password files
```
Images (`.jpg/.png`) aren't always prohibited — only delete if they're clearly not work
files and the README doesn't say otherwise.

## 9. SSH (if required)

`/etc/ssh/sshd_config` (and files in `/etc/ssh/sshd_config.d/`):
```
PermitRootLogin no
PasswordAuthentication yes   # keep 'yes' unless the README says keys only
PermitEmptyPasswords no
X11Forwarding no
MaxAuthTries 3
LoginGraceTime 60
AllowUsers alice bob         # optional: only authorized users
```
`sudo systemctl restart ssh`. (Old guides add `Protocol 2`; current OpenSSH only does
version 2 and ignores that line.) Check `~/.ssh/authorized_keys` of every user for
unknown keys.

If SSH is **not** required: `sudo apt purge openssh-server`.

## 10. Persistence / backdoors

```bash
sudo crontab -l; for u in $(cut -f1 -d: /etc/passwd); do sudo crontab -l -u $u 2>/dev/null | sed "s/^/$u: /"; done
ls -la /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.weekly /etc/cron.monthly
systemctl list-timers
ls /etc/systemd/system/                       # custom services
cat /etc/rc.local 2>/dev/null
cat /etc/hosts
sudo ss -tulpn                                # nc listening on 4444 = backdoor
```
- Check `~/.bashrc`, `~/.profile`, `/etc/profile`, `/etc/bash.bashrc` for odd aliases
  (`alias sudo=...`) or commands.
- SUID binaries that shouldn't be: `sudo find / -perm -4000 -type f 2>/dev/null`
  (e.g. SUID on `find`, `vim`, `python`, `bash` = privesc backdoor → `sudo chmod u-s <file>`).
- World-writable files in system dirs: `sudo find /etc -perm -o+w -type f`.

## 11. File permissions often scored

```bash
sudo chmod 640 /etc/shadow && sudo chown root:shadow /etc/shadow
sudo chmod 644 /etc/passwd /etc/group
sudo chmod 440 /etc/sudoers
sudo chmod 600 /boot/grub/grub.cfg
```

## 12. Kernel / network hardening (`/etc/sysctl.conf`)

```
net.ipv4.tcp_syncookies = 1
net.ipv4.ip_forward = 0
net.ipv4.conf.all.accept_redirects = 0
net.ipv4.conf.all.send_redirects = 0
net.ipv4.conf.all.accept_source_route = 0
net.ipv4.conf.all.rp_filter = 1
net.ipv4.conf.all.log_martians = 1
net.ipv4.icmp_echo_ignore_broadcasts = 1
net.ipv6.conf.all.accept_redirects = 0
kernel.randomize_va_space = 2
fs.suid_dumpable = 0
```
Apply: `sudo sysctl -p`. (Don't disable IP forwarding if the box is a router per README.)

## 13. Application configs (only when the service is required)

- **Apache**: `/etc/apache2/conf-enabled/security.conf` → `ServerTokens Prod`,
  `ServerSignature Off`, `TraceEnable Off`; remove `Indexes` from `Options`.
- **vsftpd**: `/etc/vsftpd.conf` → `anonymous_enable=NO`, `local_enable=YES`,
  `chroot_local_user=YES`, `ssl_enable=YES` if possible.
- **Samba**: `/etc/samba/smb.conf` → no `guest ok = yes`, `min protocol = SMB2`.
- **MySQL/MariaDB**: `sudo mysql_secure_installation`; `bind-address = 127.0.0.1`.
- **PHP**: `/etc/php/*/apache2/php.ini` → `expose_php = Off`, `display_errors = Off`,
  `allow_url_include = Off`.

## 14. Misc points seen before

- AppArmor enabled: `sudo aa-status`.
- Auditd: `sudo apt install auditd && sudo systemctl enable --now auditd`.
- Disable Ctrl+Alt+Del reboot: `sudo systemctl mask ctrl-alt-del.target`.
- Screen lock on (Settings → Privacy / Screen Lock).
- Firefox settings (if Firefox is required) — same as Windows browser section.
