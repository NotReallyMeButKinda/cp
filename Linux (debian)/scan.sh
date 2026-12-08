#!/bin/bash

dir=${SUDO_USER:+$(getent passwd "$SUDO_USER" | cut -d: -f6)}

dir=${dir:-$HOME}



# Clean the list: drop Windows line endings, blanks and .exe entries

tr -d '\r' < "$dir/words.txt" | grep -v -e '^$' -e '\.exe' > /tmp/words.clean



check() { grep -iFf /tmp/words.clean | sed "s/^/[$1] /"; }



{

  dpkg-query -W -f='${Package}\n' | check package

  snap list 2>/dev/null | check snap

  flatpak list 2>/dev/null | check flatpak

  ps -eo user,pid,args | check process

  systemctl list-unit-files --no-legend | check service

  grep -r . /etc/cron* /var/spool/cron 2>/dev/null | check cron

  find / \( -path /proc -o -path /sys -o -path /tmp/words.clean \) -prune -o -print 2>/dev/null | check file

} > "$dir/hits.txt"



# Exact names too short for substring matching

dpkg -l | grep -E '^ii +(nc|netcat[^ ]*|john|hydra) ' >> "$dir/hits.txt"



echo "Results in $dir/hits.txt"