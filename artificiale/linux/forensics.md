# Forensics: Linux commands

Read `../general/forensics-basics.md` first.

## Find a hidden / specific file
```bash
sudo find / -iname "*name*" 2>/dev/null
sudo find /home -name ".*" -type f 2>/dev/null
```

## Hash of a file
```bash
sha256sum file
md5sum file
sha1sum file
```

## Decode a string
```bash
echo 'aGVsbG8=' | base64 -d                       # Base64
echo '68656c6c6f' | xxd -r -p                     # Hex
echo 'uryyb' | tr 'A-Za-z' 'N-ZA-Mn-za-m'         # ROT13
echo '0110100001101001' | perl -lpe '$_=pack"B*",$_'   # Binary
python3 -c "import urllib.parse,sys;print(urllib.parse.unquote(sys.argv[1]))" 'hello%20world'  # URL
```
Caesar shift by N other than 13: change the `tr` ranges, e.g. shift 3 →
`tr 'A-Za-z' 'X-ZA-Wx-za-w'` to decode.

## Users, groups, UIDs
```bash
id <user>
getent passwd <user>
getent group <group>
cat /etc/passwd
```

## Which port / process is listening
```bash
sudo ss -tulpn
```

## Who / when (logs)
```bash
sudo less /var/log/auth.log      # sudo use, logins, user creation
last                             # login history
lastlog                          # last login per user (Debian 13+: lastlog2)
journalctl -u <service>
cat /home/*/.bash_history
```

## Hidden data in files
```bash
file something.txt               # real file type, ignores the extension
strings file | less              # readable text inside binaries
exiftool file.jpg                # metadata, if installed
```

## Cron, timers, software, shares
```bash
crontab -l -u <user>
ls /etc/cron.*
systemctl list-timers
apt list --installed
grep -v '^[#;]' /etc/samba/smb.conf | grep -v '^$'
```

Trash: `~/.local/share/Trash/files/`.
