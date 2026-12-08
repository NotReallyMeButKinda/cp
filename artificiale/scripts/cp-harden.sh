#!/usr/bin/env bash
# cp-harden.sh - CyberPatriot hardening helper for Debian / Linux Mint
#
# Practice tool for training images. Check the current CyberPatriot rules before
# using any pre-written script in a scored round.
#
# Usage:
#   sudo ./cp-harden.sh            # normal mode
#   sudo ./cp-harden.sh --dry-run  # practice mode: finds problems, changes nothing
#
# Swipe controls:
#   <- / a / h   remove / fix   (swipe left)
#   -> / d / l   keep / skip    (swipe right)
#   u            undo the last swipe
#   q            stop and go to review
#
# Nothing is changed until you confirm on the review screen. Edited files are
# backed up to /root/cp-backups/<time>/ and removed files are moved there.

set -u

LOG_FILE="/var/log/cp-harden.log"
BACKUP_DIR="/root/cp-backups"
BACKUP_SESSION=""
MIN_UID=1000
MAX_UID=59999
DRY_RUN=0
APT_DIR="/etc/apt"
SEP=$'\x1f'                       # field separator for internal records
SWIPE_LEFT="REMOVE"
SWIPE_RIGHT="KEEP"
OWNED_CACHE=""
declare -A BACKED_UP=()

# Password policy values (same as artificiale/linux/checklist.md)
PASS_MAX=90
PASS_MIN=7
PASS_WARN=14
PWQ_WANT=(minlen=12 ucredit=-1 lcredit=-1 dcredit=-1 ocredit=-1)

# ---------- app list ----------
# Commonly planted / unwanted software. Format:  package|category|why it's flagged
# Edit freely. FTP / Remote access / File sharing / Server entries get an extra
# warning, because the README sometimes lists them as critical services.
APP_LIST=$(cat <<'EOF'
# --- FTP ---
vsftpd|FTP|FTP server - sends passwords in plain text
proftpd-basic|FTP|FTP server - sends passwords in plain text
proftpd-core|FTP|FTP server - sends passwords in plain text
pure-ftpd|FTP|FTP server - sends passwords in plain text
tftpd-hpa|FTP|TFTP server - no authentication at all
atftpd|FTP|TFTP server - no authentication at all
tftp-hpa|FTP|TFTP client
filezilla|FTP|FTP client app
ftp|FTP|Plain-text FTP client
tnftp|FTP|Plain-text FTP client
lftp|FTP|FTP client
# --- Remote access ---
telnetd|Remote access|Telnet server - plain-text logins
inetutils-telnetd|Remote access|Telnet server - plain-text logins
telnet|Remote access|Plain-text remote login client
inetutils-telnet|Remote access|Plain-text remote login client
rsh-server|Remote access|rsh/rlogin server - no encryption
rsh-redone-server|Remote access|rsh/rlogin server - no encryption
rsh-client|Remote access|rsh/rlogin client
xinetd|Remote access|Legacy super-server, often used to start telnet/ftp
openbsd-inetd|Remote access|Legacy super-server, often used to start telnet/ftp
x11vnc|Remote access|VNC server - remote desktop access
tightvncserver|Remote access|VNC server - remote desktop access
tigervnc-standalone-server|Remote access|VNC server - remote desktop access
vino|Remote access|GNOME VNC desktop sharing
xrdp|Remote access|RDP server - remote desktop access
# --- File sharing ---
samba|File sharing|Windows file sharing server
nfs-kernel-server|File sharing|NFS file sharing server
netatalk|File sharing|Apple file sharing server
# --- Torrent / P2P ---
transmission-gtk|Torrent / P2P|BitTorrent client
transmission-qt|Torrent / P2P|BitTorrent client
transmission-daemon|Torrent / P2P|BitTorrent background service
transmission-cli|Torrent / P2P|BitTorrent client
deluge|Torrent / P2P|BitTorrent client
deluged|Torrent / P2P|BitTorrent background service
qbittorrent|Torrent / P2P|BitTorrent client
ktorrent|Torrent / P2P|BitTorrent client
amule|Torrent / P2P|P2P file sharing
frostwire|Torrent / P2P|P2P file sharing
# --- Games (anything else in the "games" section is found automatically) ---
aisleriot|Game|Solitaire
gnome-mines|Game|Minesweeper
gnome-sudoku|Game|Sudoku
gnome-mahjongg|Game|Mahjongg
gnome-chess|Game|Chess
four-in-a-row|Game|Game
iagno|Game|Game
quadrapassel|Game|Tetris clone
swell-foop|Game|Game
tali|Game|Game
lightsoff|Game|Game
hitori|Game|Game
gnome-robots|Game|Game
gnome-nibbles|Game|Game
gnome-klotski|Game|Game
gnome-taquin|Game|Game
gnome-tetravex|Game|Game
gnome-2048|Game|Game
freeciv-client-gtk3|Game|Game
supertux|Game|Game
supertuxkart|Game|Game
minetest|Game|Game
0ad|Game|Game
openarena|Game|Game
wesnoth|Game|Game
pingus|Game|Game
extremetuxracer|Game|Game
nethack-console|Game|Game
bsdgames|Game|Collection of terminal games
sl|Game|Joke "steam locomotive" program
# --- Servers (only remove if the README doesn't need them) ---
apache2|Server|Web server
nginx|Server|Web server
lighttpd|Server|Web server
bind9|Server|DNS server
postfix|Server|Mail server
sendmail|Server|Mail server
dovecot-imapd|Server|Mail (IMAP) server
dovecot-pop3d|Server|Mail (POP3) server
snmpd|Server|SNMP agent - often leaks system info
squid|Server|Proxy server
mysql-server|Server|Database server
mariadb-server|Server|Database server
postgresql|Server|Database server
isc-dhcp-server|Server|DHCP server
# --- Hacking tools ---
john|Hacking tool|Password cracker
hashcat|Hacking tool|Password cracker
ophcrack|Hacking tool|Password cracker
fcrackzip|Hacking tool|Zip password cracker
hydra|Hacking tool|Login brute-forcer
hydra-gtk|Hacking tool|Login brute-forcer
medusa|Hacking tool|Login brute-forcer
ncrack|Hacking tool|Login brute-forcer
nmap|Hacking tool|Network scanner
zenmap|Hacking tool|Network scanner
masscan|Hacking tool|Network scanner
netdiscover|Hacking tool|Network scanner
wireshark|Hacking tool|Packet sniffer
wireshark-qt|Hacking tool|Packet sniffer
tshark|Hacking tool|Packet sniffer
ettercap-graphical|Hacking tool|Man-in-the-middle tool
ettercap-text-only|Hacking tool|Man-in-the-middle tool
dsniff|Hacking tool|Password sniffer
aircrack-ng|Hacking tool|Wi-Fi cracker
kismet|Hacking tool|Wireless sniffer
nikto|Hacking tool|Web vulnerability scanner
sqlmap|Hacking tool|SQL injection tool
metasploit-framework|Hacking tool|Exploit framework
netcat-traditional|Hacking tool|Netcat (can open backdoor shells)
ncat|Hacking tool|Netcat (can open backdoor shells)
socat|Hacking tool|Can open backdoor shells / relays
logkeys|Hacking tool|Keylogger
macchanger|Hacking tool|MAC address spoofer
yersinia|Hacking tool|Network attack tool
EOF
)
# Snaps that are part of the system, never shown in the app swipe
SNAP_SKIP_RE='^(core[0-9]*|snapd|bare|gtk-common-themes|gnome-[0-9].*|kf5-.*|kde-.*|mesa-.*|snapd-desktop-integration|firmware-updater|desktop-security-center|prompting-client|snap-store)$'

# ---------- colors ----------
if [[ -t 1 ]]; then
  RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; BLUE=$'\e[34m'
  BOLD=$'\e[1m'; DIM=$'\e[2m'; RESET=$'\e[0m'
else
  RED=""; GREEN=""; YELLOW=""; BLUE=""; BOLD=""; DIM=""; RESET=""
fi

# =====================================================================
#  Helpers
# =====================================================================
log() {
  local msg
  msg="$(date '+%F %T') $*"
  [[ $DRY_RUN -eq 1 ]] && msg="$msg [dry-run]"
  if [[ -w "$LOG_FILE" || ( ! -e "$LOG_FILE" && -w "$(dirname "$LOG_FILE")" ) ]]; then
    echo "$msg" >> "$LOG_FILE"
  fi
}

info() { echo "${BLUE}[*]${RESET} $*"; }
ok()   { echo "${GREEN}[+]${RESET} $*"; }
warn() { echo "${YELLOW}[!]${RESET} $*"; }
err()  { echo "${RED}[x]${RESET} $*"; }

pause() { read -rsn1 -p "${DIM}Press any key to continue...${RESET}"; echo; }

confirm_yes() {   # confirm_yes "prompt"  -> succeeds only if the user types yes
  local ans
  read -rp "$1 Type ${BOLD}yes${RESET} to continue: " ans
  [[ $ans == yes ]]
}

cleanup() {
  tput cnorm 2>/dev/null; stty sane 2>/dev/null
  [[ -n $OWNED_CACHE ]] && rm -f "$OWNED_CACHE"
}
trap cleanup EXIT
trap 'cleanup; echo; exit 130' INT

require_root() {
  if [[ $EUID -ne 0 ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      warn "Not running as root: many checks can't read what they need."
      warn "For a full practice run use:  sudo $0 --dry-run"
      sleep 2
    else
      err "This script must be run as root:  sudo $0"
      err "Or try it safely with:            sudo $0 --dry-run"
      exit 1
    fi
  fi
}

check_os() {
  local id="" id_like=""
  if [[ -r /etc/os-release ]]; then
    # shellcheck disable=SC1091
    id=$(. /etc/os-release; echo "${ID:-}")
    # shellcheck disable=SC1091
    id_like=$(. /etc/os-release; echo "${ID_LIKE:-}")
  fi
  case " $id $id_like " in
    *" debian "*|*" linuxmint "*|*" ubuntu "*) ;;
    *)
      warn "This script is written for Debian / Linux Mint (detected: ${id:-unknown})."
      read -rp "Continue anyway? [y/N] " a
      [[ $a == [yY]* ]] || exit 1
      ;;
  esac
}

backup_session_dir() {
  if [[ -z $BACKUP_SESSION ]]; then
    BACKUP_SESSION="$BACKUP_DIR/$(date '+%Y%m%d-%H%M%S')"
    mkdir -p "$BACKUP_SESSION" && chmod 700 "$BACKUP_DIR"
  fi
}

# Copy a file into the session backup folder (keeping its full path), once.
backup_file() {
  local f=$1
  [[ $DRY_RUN -eq 1 || -n ${BACKED_UP[$f]:-} || ! -e $f ]] && return 0
  backup_session_dir
  cp -a --parents "$f" "$BACKUP_SESSION"/ && BACKED_UP[$f]=1
  log "Backed up $f to $BACKUP_SESSION$f"
}

# Move a file into the backup folder (removes it from the system, but keeps a copy).
stash_file() {
  local f=$1
  [[ -e $f || -L $f ]] || return 1
  backup_session_dir
  mkdir -p "$BACKUP_SESSION$(dirname "$f")" && mv -f -- "$f" "$BACKUP_SESSION$f" || return 1
  BACKED_UP[$f]=1
  log "Moved $f to $BACKUP_SESSION$f"
}

restore_file() {   # put back the backup copy of a file
  [[ -e $BACKUP_SESSION$1 ]] && cp -a "$BACKUP_SESSION$1" "$1"
}

# Comment out one line of a file.
comment_line() {   # comment_line <file> <line number>
  backup_file "$1"
  sed -i "${2}s/^/# disabled by cp-harden: /" "$1"
}

# set_kv <file> <key> <full line>
# Replaces every uncommented line that sets <key>, or appends the line if there is none.
set_kv() {
  local f=$1 key_re=${2//./\\.} line=$3 esc
  backup_file "$f"
  [[ -e $f ]] || touch "$f"
  if grep -Eq "^[[:space:]]*${key_re}([[:space:]]|=|$)" "$f"; then
    esc=$(printf '%s' "$line" | sed 's/[&#\\]/\\&/g')
    sed -i -E "s#^[[:space:]]*${key_re}([[:space:]]|=|$).*#${esc}#" "$f"
  else
    [[ -s $f && -n $(tail -c1 "$f") ]] && echo >> "$f"
    printf '%s\n' "$line" >> "$f"
  fi
}

pkg_installed() { dpkg-query -W -f='${db:Status-Abbrev}' "$1" 2>/dev/null | grep -q '^ii'; }

apt_install() { DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"; }

human_users() {
  getent passwd | awk -F: -v min="$MIN_UID" -v max="$MAX_UID" '$3 >= min && $3 <= max {print $1}'
}

# Home folders of root and human users
user_homes() {
  getent passwd | awk -F: -v min="$MIN_UID" -v max="$MAX_UID" \
    '($3 == 0 || ($3 >= min && $3 <= max)) && $6 != "/" {print $1 ":" $6}'
}

# A list of every file that belongs to an installed package (used to spot planted files).
build_owned_cache() {
  [[ -n $OWNED_CACHE && -s $OWNED_CACHE ]] && return
  OWNED_CACHE=$(mktemp)
  cat /var/lib/dpkg/info/*.list 2>/dev/null | sort -u > "$OWNED_CACHE"
}

# Reads paths on stdin, prints the ones no package owns. Call build_owned_cache first.
filter_unowned() {
  awk 'NR == FNR { owned[$0] = 1; next }
       { p = $0; alt = p
         if (sub(/^\/usr/, "", alt) == 0) alt = "/usr" p
         if (!(p in owned) && !(alt in owned)) print p }' "$OWNED_CACHE" -
}

# Read one keypress and translate it into an action.
read_key() {
  local k rest=""
  IFS= read -rsn1 k
  if [[ $k == $'\e' ]]; then
    IFS= read -rsn2 -t 0.05 rest
    k+="$rest"
  fi
  case $k in
    $'\e[D'|a|A|h) echo left ;;
    $'\e[C'|d|D|l) echo right ;;
    u|U)           echo undo ;;
    q|Q)           echo quit ;;
    *)             echo other ;;
  esac
}

# =====================================================================
#  Generic swipe engine (used by every swipe feature)
# =====================================================================
card_header() {   # card_header <title> <index> <total> <big text>
  clear
  echo "${BOLD}  $1${RESET}   ${DIM}card $2 of $3${RESET}"
  [[ $DRY_RUN -eq 1 ]] && echo "  ${YELLOW}DRY RUN - nothing will actually be changed${RESET}"
  echo
  echo "  +----------------------------------------------+"
  printf "  |  %-44s|\n" ""
  printf "  |  ${BOLD}%-44.44s${RESET}|\n" "$4"
  printf "  |  %-44s|\n" ""
  echo "  +----------------------------------------------+"
  echo
}

card_footer() {
  echo
  echo "  ${RED}<- ${SWIPE_LEFT}${RESET}  (left / a)          (right / d)  ${GREEN}${SWIPE_RIGHT} ->${RESET}"
  echo "  ${DIM}u = undo   q = finish and review${RESET}"
}

swipe_animation() {
  local dir=$1 label=$2 i pad
  for i in 1 2 3 4 5 6; do
    printf "\r\e[K"
    if [[ $dir == left ]]; then
      pad=$(printf '%*s' $(((6 - i) * 6)) '')
      printf "  %s%s" "$pad" "${RED}<<< $label${RESET}"
    else
      pad=$(printf '%*s' $((i * 6)) '')
      printf "  %s%s" "$pad" "${GREEN}$label >>>${RESET}"
    fi
    sleep 0.03
  done
  echo
}

# swipe_engine <items array name> <decisions array name> <draw function> <label function>
swipe_engine() {
  local -n _se_items=$1 _se_dec=$2
  local draw=$3 label=$4 i=0 key
  tput civis 2>/dev/null
  while (( i < ${#_se_items[@]} )); do
    "$draw" "${_se_items[i]}" $((i + 1)) "${#_se_items[@]}"
    key=$(read_key)
    case $key in
      left|right)
        swipe_animation "$key" "$("$label" "${_se_items[i]}")"
        _se_dec[i]=$key; ((i++)) ;;
      undo) (( i > 0 )) && { ((i--)); unset '_se_dec[i]'; } ;;
      quit) break ;;
    esac
  done
  tput cnorm 2>/dev/null
}

# review_decisions <items> <decisions> <output array name> <label function>
review_decisions() {
  local -n _rv_items=$1 _rv_dec=$2 _rv_out=$3
  local label=$4 idx
  _rv_out=()
  clear
  echo "${BOLD}  Review${RESET}"
  echo
  for idx in "${!_rv_items[@]}"; do
    case ${_rv_dec[idx]:-} in
      left)  printf "  ${RED}%-8s${RESET} %s\n" "$SWIPE_LEFT" "$("$label" "${_rv_items[idx]}")"
             _rv_out+=("${_rv_items[idx]}") ;;
      right) printf "  ${GREEN}%-8s${RESET} %s\n" "$SWIPE_RIGHT" "$("$label" "${_rv_items[idx]}")" ;;
      *)     printf "  ${DIM}%-8s %s (not swiped)${RESET}\n" "SKIP" "$("$label" "${_rv_items[idx]}")" ;;
    esac
  done
  echo
}

label_plain() { echo "$1"; }

# =====================================================================
#  Issue engine: checks call add_issue, then you swipe left to fix.
# =====================================================================
declare -a ISSUE_CAT=() ISSUE_TITLE=() ISSUE_DETAIL=() ISSUE_WARN=() ISSUE_FIXDESC=() ISSUE_FIXFN=() ISSUE_ARG=()

reset_issues() {
  ISSUE_CAT=(); ISSUE_TITLE=(); ISSUE_DETAIL=(); ISSUE_WARN=()
  ISSUE_FIXDESC=(); ISSUE_FIXFN=(); ISSUE_ARG=()
}

# add_issue <category> <title> <details> <warning or ""> <what the fix does> <fix function> [argument]
# Use fix function "fix_manual" for things the script won't change; the argument is the instructions.
add_issue() {
  ISSUE_CAT+=("$1"); ISSUE_TITLE+=("$2"); ISSUE_DETAIL+=("$3"); ISSUE_WARN+=("$4")
  ISSUE_FIXDESC+=("$5"); ISSUE_FIXFN+=("$6"); ISSUE_ARG+=("${7:-}")
}

label_issue() { echo "${ISSUE_CAT[$1]}: ${ISSUE_TITLE[$1]}"; }

draw_issue_card() {
  local i=$1 line
  card_header "${ISSUE_CAT[i]}" "$2" "$3" "${ISSUE_TITLE[i]}"
  printf '%s\n' "${ISSUE_DETAIL[i]}" | head -n 16 | cut -c1-100 | sed 's/^/  /'
  if [[ -n ${ISSUE_WARN[i]} ]]; then
    echo
    while IFS= read -r line; do echo "  ${YELLOW}! $line${RESET}"; done <<< "${ISSUE_WARN[i]}"
  fi
  echo
  if [[ ${ISSUE_FIXFN[i]} == fix_manual ]]; then
    echo "  ${DIM}The script won't change this for you. Swipe left to add it to your to-do list.${RESET}"
  else
    echo "  ${DIM}Swiping left will: ${ISSUE_FIXDESC[i]}${RESET}"
  fi
  card_footer
}

apply_issue() {
  local i=$1 fn=${ISSUE_FIXFN[$1]}
  if [[ $fn == fix_manual ]]; then
    warn "To do by hand - $(label_issue "$i"): ${ISSUE_ARG[i]}"
    return
  fi
  if [[ $DRY_RUN -eq 1 ]]; then
    ok "[dry-run] would: ${ISSUE_FIXDESC[i]}  ($(label_issue "$i"))"
    log "Would fix: $(label_issue "$i") - ${ISSUE_FIXDESC[i]}"
    return
  fi
  if "$fn" "${ISSUE_ARG[i]}"; then
    ok "Fixed: $(label_issue "$i")"
    log "Fixed: $(label_issue "$i") - ${ISSUE_FIXDESC[i]}"
  else
    err "Failed: $(label_issue "$i")"
    log "FAILED to fix: $(label_issue "$i")"
  fi
}

# run_audit <title> <check function>...
run_audit() {
  local title=$1 fn i
  shift
  local -a items=() decisions=() to_fix=()
  SWIPE_LEFT="FIX"; SWIPE_RIGHT="SKIP"
  reset_issues
  clear
  info "$title: checking..."
  for fn in "$@"; do "$fn"; done

  if (( ${#ISSUE_TITLE[@]} == 0 )); then
    ok "No problems found."
    pause; return
  fi
  items=("${!ISSUE_TITLE[@]}")
  info "Found ${#items[@]} thing(s) to look at."
  sleep 1

  swipe_engine items decisions draw_issue_card label_issue
  review_decisions items decisions to_fix label_issue

  if (( ${#to_fix[@]} == 0 )); then
    info "Nothing marked to fix."; pause; return
  fi
  if ! confirm_yes "Fix ${#to_fix[@]} item(s)? Files are backed up first."; then
    info "Cancelled. Nothing was changed."; pause; return
  fi
  echo
  # Backwards, so line numbers in the same file stay valid.
  for (( i = ${#to_fix[@]} - 1; i >= 0; i-- )); do
    apply_issue "${to_fix[i]}"
  done
  [[ $DRY_RUN -eq 0 && -n $BACKUP_SESSION ]] && info "Backups are in $BACKUP_SESSION"
  echo
  pause
}

# ---------- generic fix functions (argument is one string) ----------
fix_manual()       { :; }
fix_stash()        { stash_file "$1"; }
fix_comment()      { local f n; IFS=$SEP read -r f n <<< "$1"; comment_line "$f" "$n"; }
fix_disable_unit() { systemctl disable --now "$1"; }
fix_chmod_ow()     { chmod o-w "$1"; }

# =====================================================================
#  1) Swipe users
# =====================================================================
# Users the script will never delete: root and whoever is running it.
is_protected() {
  local u=$1
  [[ $u == root ]] && return 0
  [[ -n ${SUDO_USER:-} && $u == "$SUDO_USER" ]] && return 0
  [[ $u == "$(logname 2>/dev/null)" ]] && return 0
  [[ $u == "$(id -un)" ]] && return 0
  return 1
}

has_login_shell() {
  local shell=$1
  [[ $shell == */nologin || $shell == */false || -z $shell ]] && return 1
  grep -qxF "$shell" /etc/shells 2>/dev/null
}

# Candidates are:
#  - normal human accounts (UID 1000-59999)
#  - any non-root account with UID 0 (a hidden-root backdoor)
#  - system accounts (UID < 1000) that have a real login shell (suspicious)
get_candidate_users() {
  local name uid shell
  while IFS=: read -r name _ uid _ _ _ shell; do
    if (( uid >= MIN_UID && uid <= MAX_UID )); then
      echo "$name"
    elif [[ $uid -eq 0 && $name != root ]]; then
      echo "$name"
    elif (( uid > 0 && uid < MIN_UID )) && has_login_shell "$shell"; then
      echo "$name"
    fi
  done < <(getent passwd) | sort -u
}

draw_user_card() {
  local user=$1 index=$2 total=$3
  local entry uid gid home shell groups pw_status last_login=""
  entry=$(getent passwd "$user")
  IFS=: read -r _ _ uid gid _ home shell <<< "$entry"
  groups=$(id -nG "$user" 2>/dev/null | tr ' ' ',')

  pw_status=$(passwd -S "$user" 2>/dev/null | awk '{print $2}')
  case $pw_status in
    P)  pw_status="set" ;;
    L)  pw_status="locked" ;;
    NP) pw_status="${RED}NONE (no password!)${RESET}" ;;
    *)  pw_status="${DIM}unknown (needs root)${RESET}" ;;
  esac

  if command -v lastlog >/dev/null 2>&1; then
    last_login=$(lastlog -u "$user" 2>/dev/null | tail -n +2 | sed -E 's/^[^ ]+ +//')
  fi
  [[ -z $last_login ]] && last_login="unknown"

  card_header "User Swipe" "$index" "$total" "$user"
  echo "  UID / GID   : $uid / $gid"
  echo "  Groups      : ${groups:-none}"
  echo "  Home        : $home"
  echo "  Shell       : $shell"
  echo "  Password    : $pw_status"
  echo "  Last login  : $last_login"
  echo
  [[ $uid -eq 0 ]] && echo "  ${RED}${BOLD}!! UID 0 - this account has ROOT powers !!${RESET}"
  (( uid < MIN_UID && uid != 0 )) && echo "  ${YELLOW}! System account with a login shell${RESET}"
  [[ ,$groups, == *,sudo,* || ,$groups, == *,admin,* ]] && echo "  ${YELLOW}! Administrator (in sudo group)${RESET}"
  card_footer
}

swipe_users() {
  local -a users=() decisions=() to_remove=()
  local u
  SWIPE_LEFT="REMOVE"; SWIPE_RIGHT="KEEP"

  for u in $(get_candidate_users); do
    is_protected "$u" || users+=("$u")
  done
  if [[ ${#users[@]} -eq 0 ]]; then
    info "No removable user accounts found."; pause; return
  fi

  swipe_engine users decisions draw_user_card label_plain
  review_decisions users decisions to_remove label_plain

  if [[ ${#to_remove[@]} -eq 0 ]]; then
    info "Nothing marked for removal."; pause; return
  fi

  warn "Check this against the authorized users list in the README before confirming!"
  echo
  local remove_home=0 ans
  read -rp "Also delete their home directories? (may contain forensics answers) [y/N] " ans
  [[ $ans == [yY]* ]] && remove_home=1

  if ! confirm_yes "Remove ${#to_remove[@]} user(s)?"; then
    info "Cancelled. No users were removed."; pause; return
  fi

  backup_account_files

  local args out
  for u in "${to_remove[@]}"; do
    if is_protected "$u"; then
      warn "Skipping protected user $u"; continue
    fi
    args=()
    [[ $remove_home -eq 1 ]] && args+=(--remove-home)

    if [[ $DRY_RUN -eq 1 ]]; then
      ok "[dry-run] would run: deluser ${args[*]} $u"
      log "Would remove user $u (home removed: $remove_home)"
      continue
    fi

    if out=$(deluser "${args[@]}" "$u" 2>&1); then
      ok "Removed $u"
      log "Removed user $u (home removed: $remove_home)"
    else
      err "Could not remove $u: $out"
      [[ $(id -u "$u" 2>/dev/null) == 0 ]] && \
        warn "UID 0 accounts often have to be removed by hand: sudo vipw  (and sudo vipw -s)"
      log "FAILED to remove user $u: $out"
    fi
  done
  echo
  pause
}

backup_account_files() {
  local f
  for f in /etc/passwd /etc/shadow /etc/group /etc/gshadow; do backup_file "$f"; done
  [[ $DRY_RUN -eq 0 ]] && ok "Backed up account files to $BACKUP_SESSION"
}

# =====================================================================
#  2) Swipe admins + sudoers check
# =====================================================================
ADMIN_GROUPS=(sudo admin wheel adm)

admin_groups_of() {
  local g mine
  local -a out=()
  mine=" $(id -nG "$1" 2>/dev/null) "
  for g in "${ADMIN_GROUPS[@]}"; do [[ $mine == *" $g "* ]] && out+=("$g"); done
  echo "${out[*]}"
}

get_admin_users() {
  local g
  for g in "${ADMIN_GROUPS[@]}"; do
    getent group "$g" | cut -d: -f4 | tr ',' '\n'
  done | grep -v '^$' | sort -u
}

draw_admin_card() {
  local user=$1
  card_header "Admin Swipe" "$2" "$3" "$user"
  echo "  Admin groups: ${RED}$(admin_groups_of "$user")${RESET}"
  echo "  All groups  : $(id -nG "$user" 2>/dev/null | tr ' ' ',')"
  if command -v sudo >/dev/null 2>&1 && [[ $EUID -eq 0 ]]; then
    echo "  sudo rights :"
    sudo -l -U "$user" 2>/dev/null | sed -n '/may run the following/,$p' | tail -n +2 | head -n 6 | sed 's/^ */      /'
  fi
  echo
  echo "  ${DIM}Is this user listed as an ADMINISTRATOR in the README?${RESET}"
  echo "  ${DIM}'adm' lets a user read system logs - only admins should have it.${RESET}"
  card_footer
}

swipe_admins() {
  local -a admins=() decisions=() to_demote=()
  local u g line
  SWIPE_LEFT="DEMOTE"; SWIPE_RIGHT="KEEP"

  while read -r u; do
    [[ -z $u || $u == root ]] && continue
    is_protected "$u" && continue
    admins+=("$u")
  done < <(get_admin_users)

  if (( ${#admins[@]} )); then
    swipe_engine admins decisions draw_admin_card label_plain
    review_decisions admins decisions to_demote label_plain
    if (( ${#to_demote[@]} )) && confirm_yes "Remove admin rights from ${#to_demote[@]} user(s)?"; then
      backup_account_files
      for u in "${to_demote[@]}"; do
        for g in $(admin_groups_of "$u"); do
          if [[ $DRY_RUN -eq 1 ]]; then
            ok "[dry-run] would run: gpasswd -d $u $g"
          elif gpasswd -d "$u" "$g" >/dev/null; then
            ok "Removed $u from $g"; log "Removed $u from group $g"
          else
            err "Could not remove $u from $g"
          fi
        done
      done
    fi
  else
    info "No other admins found (besides you)."
  fi

  echo
  read -rp "Users the README says SHOULD be admins (space-separated, Enter to skip): " line
  for u in $line; do
    if ! id "$u" >/dev/null 2>&1; then warn "No such user: $u"; continue; fi
    if [[ " $(id -nG "$u") " == *" sudo "* ]]; then info "$u is already in sudo"; continue; fi
    if [[ $DRY_RUN -eq 1 ]]; then
      ok "[dry-run] would run: usermod -aG sudo $u"
    else
      backup_account_files
      usermod -aG sudo "$u" && { ok "Added $u to sudo"; log "Added $u to group sudo"; }
    fi
  done
  echo
  pause

  run_audit "Sudoers check" check_sudoers
}

check_sudoers() {
  local f n line reason base
  for f in /etc/sudoers /etc/sudoers.d/*; do
    [[ -f $f ]] || continue
    base=$(basename "$f")
    # sudo ignores files in sudoers.d with a dot or ending in ~
    [[ $f == /etc/sudoers.d/* && ( $base == *.* || $base == *~ ) ]] && continue
    n=0
    while IFS= read -r line || [[ -n $line ]]; do
      ((n++))
      [[ $line =~ ^[[:space:]]*(#|$) ]] && continue
      [[ $line =~ ^[[:space:]]*@include ]] && continue
      reason=""
      if [[ $line == *NOPASSWD* || $line == *'!authenticate'* ]]; then
        reason="Lets someone use sudo WITHOUT a password."
      elif [[ $line =~ ^[[:space:]]*Defaults ]]; then
        [[ $line == *'!env_reset'* || $line == *LD_PRELOAD* || $line == *visiblepw* ]] && \
          reason="Unsafe sudo default setting."
      elif [[ $line =~ ^[[:space:]]*(User_Alias|Runas_Alias|Host_Alias|Cmnd_Alias)[[:space:]] ]]; then
        continue
      elif [[ $line =~ ^[[:space:]]*root[[:space:]] || $line =~ ^[[:space:]]*%(sudo|admin)[[:space:]] ]]; then
        continue
      else
        reason="Gives sudo rights directly to a user or group (not through the sudo group)."
      fi
      [[ -z $reason ]] && continue
      add_issue "Sudoers" "$base line $n" \
        "File: $f"$'\n'"Line $n: $line"$'\n\n'"$reason" \
        "Only keep this if the README says this user/group must have it." \
        "comment out this line (checked with visudo first)" fix_sudoers_line "$f$SEP$n"
    done < "$f"
  done
}

fix_sudoers_line() {
  local f n tmp
  IFS=$SEP read -r f n <<< "$1"
  tmp=$(mktemp) || return 1
  cat "$f" > "$tmp" && sed -i "${n}s/^/# disabled by cp-harden: /" "$tmp" || { rm -f "$tmp"; return 1; }
  if visudo -cf "$tmp" >/dev/null 2>&1; then
    backup_file "$f"
    cat "$tmp" > "$f"
    rm -f "$tmp"
  else
    rm -f "$tmp"
    err "visudo says the result would be broken - left $f unchanged"
    return 1
  fi
}

# =====================================================================
#  3) Swipe installed apps (debs, snaps, flatpaks)
# =====================================================================
declare -A APP_CATEGORY=() APP_NOTE=()
APP_ORDER=()

load_app_list() {
  local pkg category note
  APP_ORDER=()
  while IFS='|' read -r pkg category note; do
    [[ -z $pkg || $pkg == \#* ]] && continue
    APP_CATEGORY[$pkg]=$category
    APP_NOTE[$pkg]=$note
    APP_ORDER+=("$pkg")
  done <<< "$APP_LIST"
}

needs_readme_check() {
  case $1 in FTP|"Remote access"|"File sharing"|Server) return 0 ;; esac
  return 1
}

label_app() {
  case $1 in
    deb:*)     echo "${1#deb:}" ;;
    snap:*)    echo "${1#snap:} (snap)" ;;
    flatpak:*) echo "${1#flatpak:} (flatpak)" ;;
  esac
}

draw_app_card() {
  local kind=${1%%:*} name=${1#*:} index=$2 total=$3
  local key category note summary="" version="" units u state enabled color kind_label
  key=$name
  [[ $kind == flatpak ]] && key=$(echo "${name##*.}" | tr '[:upper:]' '[:lower:]')
  category=${APP_CATEGORY[$key]:-}
  note=${APP_NOTE[$key]:-}

  case $kind in
    deb)
      kind_label="Debian package"
      summary=$(dpkg-query -W -f='${binary:Summary}' "$name" 2>/dev/null)
      version=$(dpkg-query -W -f='${Version}' "$name" 2>/dev/null) ;;
    snap)
      kind_label="Snap"
      summary=$(snap info "$name" 2>/dev/null | awk -F': *' '$1 == "summary" {print $2; exit}')
      version=$(snap list "$name" 2>/dev/null | awk 'NR == 2 {print $2}') ;;
    flatpak)
      kind_label="Flatpak (system-wide)"
      summary=$(flatpak info "$name" 2>/dev/null | sed -n '1p')
      version=$(flatpak info "$name" 2>/dev/null | awk -F': *' '/^ *Version:/ {print $2; exit}') ;;
  esac
  if [[ -z $category ]]; then
    category="Not on the known-bad list"
    note="Keep it unless it's clearly not work software and the README doesn't mention it."
  fi
  case $category in
    "Hacking tool") color=$RED ;;
    "Not on"*)      color=$DIM ;;
    *)              color=$YELLOW ;;
  esac

  card_header "App Swipe" "$index" "$total" "$name"
  echo "  Installed as: $kind_label"
  echo "  Category    : ${color}${category}${RESET}"
  echo "  What it is  : ${summary:-unknown}"
  echo "  Version     : ${version:-unknown}"
  echo "  Why flagged : $note"

  if [[ $kind == deb ]]; then
    units=$(dpkg -L "$name" 2>/dev/null | grep -E '/systemd/system/[^/@]+\.(service|socket)$' | xargs -r -n1 basename | sort -u)
    for u in $units; do
      state=$(systemctl is-active "$u" 2>/dev/null)
      enabled=$(systemctl is-enabled "$u" 2>/dev/null)
      if [[ $state == active ]]; then
        echo "  Service     : $u ${RED}(RUNNING, ${enabled:-?})${RESET}"
      else
        echo "  Service     : $u (${state:-?}, ${enabled:-?})"
      fi
    done
  fi

  if needs_readme_check "$category"; then
    echo
    echo "  ${YELLOW}! Check the README - if this is a required service, KEEP it${RESET}"
    echo "  ${YELLOW}  (and secure it instead).${RESET}"
  fi
  card_footer
}

swipe_apps() {
  local -a apps=() decisions=() to_remove=() debs=() snaps=() flatpaks=() sim_removed=() extras=()
  local pkg installed item sim_out p total
  SWIPE_LEFT="REMOVE"; SWIPE_RIGHT="KEEP"

  load_app_list
  info "Checking installed software..."
  installed=$(dpkg-query -W -f='${Package}\t${db:Status-Abbrev}\n' 2>/dev/null | awk -F'\t' '$2 ~ /^ii/ {print $1}')
  for pkg in "${APP_ORDER[@]}"; do
    grep -qxF "$pkg" <<< "$installed" && apps+=("deb:$pkg")
  done

  # Anything else Debian files under "games"
  while read -r pkg; do
    [[ -z $pkg || -n ${APP_CATEGORY[$pkg]:-} ]] && continue
    [[ $pkg =~ -(data|common|music|sounds|levels|l10n|doc)$ ]] && continue
    APP_CATEGORY[$pkg]="Game"
    APP_NOTE[$pkg]="Package is in the 'games' section"
    apps+=("deb:$pkg")
  done < <(dpkg-query -W -f='${Package}\t${Section}\t${db:Status-Abbrev}\n' 2>/dev/null \
           | awk -F'\t' '$3 ~ /^ii/ && $2 ~ /(^|\/)games$/ {print $1}')

  if command -v snap >/dev/null 2>&1; then
    while read -r p; do
      [[ -z $p || $p =~ $SNAP_SKIP_RE ]] && continue
      apps+=("snap:$p")
    done < <(snap list 2>/dev/null | awk 'NR > 1 {print $1}')
  fi
  if command -v flatpak >/dev/null 2>&1; then
    while read -r p; do
      [[ -n $p ]] && apps+=("flatpak:$p")
    done < <(flatpak list --system --app --columns=application 2>/dev/null)
  fi

  if [[ ${#apps[@]} -eq 0 ]]; then
    ok "No flagged apps, games, snaps or flatpaks are installed."
    info "Still worth checking by hand: /opt, /usr/local/bin, and per-user flatpaks."
    pause; return
  fi

  swipe_engine apps decisions draw_app_card label_app
  review_decisions apps decisions to_remove label_app

  if [[ ${#to_remove[@]} -eq 0 ]]; then
    info "Nothing marked for removal."; pause; return
  fi
  for item in "${to_remove[@]}"; do
    case $item in
      deb:*)     debs+=("${item#deb:}") ;;
      snap:*)    snaps+=("${item#snap:}") ;;
      flatpak:*) flatpaks+=("${item#flatpak:}") ;;
    esac
  done

  # Simulate first so we can show anything ELSE apt would remove.
  if (( ${#debs[@]} )); then
    info "Simulating removal..."
    if ! sim_out=$(LC_ALL=C apt-get -s purge "${debs[@]}" 2>&1); then
      err "apt could not plan the removal:"
      echo "$sim_out" | tail -n 15
      pause; return
    fi
    mapfile -t sim_removed < <(awk '$1 == "Purg" || $1 == "Remv" {print $2}' <<< "$sim_out")
    for p in "${sim_removed[@]}"; do
      printf '%s\n' "${debs[@]}" | grep -qxF "$p" || extras+=("$p")
    done
    if [[ ${#extras[@]} -gt 0 ]]; then
      echo
      warn "apt will ALSO remove these because they depend on what you picked:"
      printf "    ${YELLOW}%s${RESET}\n" "${extras[@]}"
      warn "If any of those are needed (check the README), answer no."
    fi
    echo
  fi

  total=$(( ${#sim_removed[@]} + ${#snaps[@]} + ${#flatpaks[@]} ))
  if ! confirm_yes "Remove $total package(s)?"; then
    info "Cancelled. Nothing was removed."; pause; return
  fi

  if [[ $DRY_RUN -eq 1 ]]; then
    (( ${#debs[@]} ))     && ok "[dry-run] would run: apt-get purge -y ${debs[*]}"
    (( ${#snaps[@]} ))    && ok "[dry-run] would run: snap remove --purge ${snaps[*]}"
    (( ${#flatpaks[@]} )) && ok "[dry-run] would run: flatpak uninstall -y --system ${flatpaks[*]}"
    log "Would remove apps: ${to_remove[*]} (plus: ${extras[*]:-none})"
    pause; return
  fi

  if (( ${#debs[@]} )); then
    if DEBIAN_FRONTEND=noninteractive apt-get purge -y "${debs[@]}"; then
      ok "Removed: ${debs[*]}"
      log "Purged packages: ${debs[*]} (plus: ${extras[*]:-none})"
    else
      err "apt-get purge failed (see output above)."
      log "FAILED to purge packages: ${debs[*]}"
    fi
  fi
  for p in "${snaps[@]}"; do
    snap remove --purge "$p" && { ok "Removed snap $p"; log "Removed snap $p"; }
  done
  for p in "${flatpaks[@]}"; do
    flatpak uninstall -y --noninteractive --system "$p" && { ok "Removed flatpak $p"; log "Removed flatpak $p"; }
  done
  echo
  pause
}

# =====================================================================
#  4) Swipe prohibited files (media, password files, PII)
# =====================================================================
MEDIA_EXT=(mp3 mp4 m4a m4v wav flac ogg oga opus aac wma avi mkv mov wmv flv webm mpg mpeg)
IMAGE_EXT=(jpg jpeg png gif bmp)
FILE_SCAN_DIRS=(/home /root /opt /srv /var/www /tmp /var/tmp /usr/local /media /mnt)
FILE_PRUNE=('*/.cache' '*/.mozilla' '*/.config' '*/.local/share/icons' '*/.local/share/flatpak'
            '*/.thunderbird' '*/snap' /usr/local/lib /usr/local/share "$BACKUP_DIR")

find_bad_files() {
  local -a dirs=() prune=() media=() images=()
  local d e
  for d in "${FILE_SCAN_DIRS[@]}"; do [[ -d $d ]] && dirs+=("$d"); done
  (( ${#dirs[@]} )) || return
  for e in "${FILE_PRUNE[@]}"; do prune+=(-o -path "$e"); done
  for e in "${MEDIA_EXT[@]}"; do media+=(-o -iname "*.$e"); done
  for e in "${IMAGE_EXT[@]}"; do images+=(-o -iname "*.$e"); done

  {
    find "${dirs[@]}" -xdev \( "${prune[@]:1}" \) -prune -o -type f \( "${media[@]:1}" \) \
      -printf "%p${SEP}Music / video file\n" 2>/dev/null
    find "${dirs[@]}" -xdev \( "${prune[@]:1}" \) -prune -o -type f \( -iname '*password*' -o -iname '*passwd*' \
      -o -iname '*credential*' -o -iname '*creditcard*' -o -iname '*credit_card*' -o -iname '*secret*' \
      -o -iname '*.kdbx' \) -printf "%p${SEP}File name looks like stored passwords / private data\n" 2>/dev/null
    find /home /root -xdev \( -path '*/.*' -o -path "$BACKUP_DIR" \) -prune -o -type f -size -2M -print0 2>/dev/null \
      | xargs -0 -r grep -IlE -i 'password[[:space:]]*[:=]|[0-9]{4}[- ][0-9]{4}[- ][0-9]{4}[- ][0-9]{4}|(^|[^0-9])[0-9]{3}-[0-9]{2}-[0-9]{4}([^0-9]|$)' 2>/dev/null \
      | sed "s/\$/${SEP}Contains passwords, card numbers or SSN-like numbers/"
    find /home /root -xdev \( -path '*/.*' -o -path "$BACKUP_DIR" \) -prune -o -type f \( "${images[@]:1}" \) \
      -printf "%p${SEP}Picture (only remove if clearly not work-related)\n" 2>/dev/null
  } | awk -F"$SEP" '!seen[$1]++'
}

label_file() { echo "${1%%"$SEP"*}"; }

draw_file_card() {
  local path=${1%%"$SEP"*} reason=${1#*"$SEP"} size owner modified type
  size=$(stat -c %s "$path" 2>/dev/null | numfmt --to=iec 2>/dev/null)
  owner=$(stat -c %U "$path" 2>/dev/null)
  modified=$(stat -c %y "$path" 2>/dev/null | cut -d. -f1)
  type=$(file -b "$path" 2>/dev/null | cut -c1-60)

  card_header "File Swipe" "$2" "$3" "$(basename "$path")"
  echo "  Path        : $path"
  echo "  Why flagged : $reason"
  echo "  Size        : ${size:-?}    Owner: ${owner:-?}"
  echo "  Modified    : ${modified:-?}"
  echo "  Type        : ${type:-?}"
  if [[ $reason == Contains* ]]; then
    echo
    echo "  ${DIM}Matching lines:${RESET}"
    grep -IE -i -m 3 'password[[:space:]]*[:=]|[0-9]{4}[- ][0-9]{4}[- ][0-9]{4}[- ][0-9]{4}|[0-9]{3}-[0-9]{2}-[0-9]{4}' "$path" 2>/dev/null \
      | cut -c1-70 | sed 's/^/    /'
  fi
  echo
  echo "  ${YELLOW}! Answer forensics questions about files BEFORE removing them.${RESET}"
  card_footer
}

swipe_files() {
  local -a files=() decisions=() to_remove=()
  local rec path
  SWIPE_LEFT="REMOVE"; SWIPE_RIGHT="KEEP"
  clear
  info "Searching for media, password files and personal data (can take a minute)..."
  while IFS= read -r rec; do [[ -n $rec ]] && files+=("$rec"); done < <(find_bad_files)

  if (( ${#files[@]} == 0 )); then
    ok "No suspicious files found."; pause; return
  fi
  swipe_engine files decisions draw_file_card label_file
  review_decisions files decisions to_remove label_file
  if (( ${#to_remove[@]} == 0 )); then
    info "Nothing marked for removal."; pause; return
  fi
  if ! confirm_yes "Move ${#to_remove[@]} file(s) to the backup folder (removes them from where they are)?"; then
    info "Cancelled."; pause; return
  fi
  for rec in "${to_remove[@]}"; do
    path=${rec%%"$SEP"*}
    if [[ $DRY_RUN -eq 1 ]]; then
      ok "[dry-run] would remove $path"
    elif stash_file "$path"; then
      ok "Removed $path"
    else
      err "Could not remove $path"
    fi
  done
  [[ $DRY_RUN -eq 0 && -n $BACKUP_SESSION ]] && info "Copies are in $BACKUP_SESSION in case you need one back."
  echo
  pause
}

# =====================================================================
#  5) APT repository / pinning check
#     Finds things that lock the system to an old release so it can't update:
#     old codenames, snapshot/archive mirrors, pin files, Default-Release,
#     insecure apt options, and held packages.
# =====================================================================
ALLOWED_SUITES=""
OS_PRETTY=""
declare -a APT_FINDINGS=()

load_release_info() {
  # shellcheck disable=SC1091
  ALLOWED_SUITES=$(. /etc/os-release 2>/dev/null
    printf '%s\n' "${VERSION_CODENAME:-}" "${UBUNTU_CODENAME:-}" "${DEBIAN_CODENAME:-}" | grep -v '^$' | sort -u)
  # shellcheck disable=SC1091
  OS_PRETTY=$(. /etc/os-release 2>/dev/null; echo "${PRETTY_NAME:-unknown}")
}

suite_ok() {   # suite_ok <suite>  -> true if it belongs to this release
  local s=$1 base
  [[ -z $ALLOWED_SUITES ]] && return 0          # can't tell, don't flag
  [[ $s == */ || $s == "*" ]] && return 0       # flat repos / wildcards
  base=${s%%/*}; base=${base%%-*}
  [[ $base == stable ]] && return 0
  grep -qxF "$base" <<< "$ALLOWED_SUITES"
}

# check_source <uri> <suites> <options>  -> prints reasons separated by ';'
check_source() {
  local uri=$1 suites=$2 opts=$3 s
  local -a reasons=()
  [[ $uri =~ snapshot\.(debian|ubuntu)\. ]] && reasons+=("snapshot mirror - frozen at an old date, no new updates")
  [[ $uri =~ archive\.debian\.org|old-releases\.ubuntu\.com ]] && reasons+=("archive of an old, unsupported release")
  [[ $uri =~ /(19|20)[0-9]{2}[01][0-9][0-3][0-9] || $uri =~ /20[0-9]{2}(/|-|$) ]] && reasons+=("URL contains a date - likely pinned to an old copy")
  [[ ${opts,,} == *trusted=yes* ]] && reasons+=("trusted=yes - skips signature checks")
  [[ ${opts,,} == *check-valid-until=no* ]] && reasons+=("check-valid-until=no - lets apt accept outdated repo data")
  for s in $suites; do
    suite_ok "$s" || reasons+=("suite '$s' is not this system's release ($(echo "$ALLOWED_SUITES" | paste -sd/))")
  done
  local IFS=';'
  echo "${reasons[*]}"
}

add_finding() { APT_FINDINGS+=("$1$SEP$2$SEP$3$SEP$4"); }   # kind file lines reason

scan_list_file() {
  local f=$1 n=0 line rest opts uri suite reason
  while IFS= read -r line || [[ -n $line ]]; do
    ((n++))
    [[ $line =~ ^[[:space:]]*deb(-src)?[[:space:]] ]] || continue
    opts=""
    [[ $line =~ \[([^]]*)\] ]] && opts=${BASH_REMATCH[1]}
    rest=$(sed -E 's/\[[^]]*\]//' <<< "$line")
    read -r _ uri suite _ <<< "$rest"
    reason=$(check_source "$uri" "$suite" "$opts")
    [[ -n $reason ]] && add_finding list_line "$f" "$n,$n" "$reason"
  done < "$f"
}

scan_sources_file() {   # deb822 format (*.sources)
  local f=$1 start end uris suites enabled opts uri reason all
  while IFS=$SEP read -r start end uris suites enabled opts; do
    [[ $enabled == no ]] && continue
    all=""
    for uri in $uris; do
      reason=$(check_source "$uri" "$suites" "$opts")
      [[ -n $reason ]] && all+="${all:+;}$reason"
    done
    [[ -n $all ]] && add_finding stanza "$f" "$start,$end" "$(tr ';' '\n' <<< "$all" | sort -u | paste -sd';')"
  done < <(awk -v SEP="$SEP" '
    function flush() {
      if (start) print start SEP last SEP uris SEP suites SEP enabled SEP opts
      start = 0; uris = suites = enabled = opts = ""
    }
    /^[ \t]*#/ { next }
    /^[ \t]*$/ { flush(); next }
    {
      if (!start) start = NR
      last = NR
      i = index($0, ":"); if (!i) next
      key = tolower(substr($0, 1, i - 1)); val = substr($0, i + 1)
      gsub(/^[ \t]+|[ \t]+$/, "", val)
      if (key == "uris") uris = val
      else if (key == "suites") suites = val
      else if (key == "enabled") enabled = tolower(val)
      else if (key == "trusted" && tolower(val) == "yes") opts = opts " trusted=yes"
      else if (key == "check-valid-until" && tolower(val) == "no") opts = opts " check-valid-until=no"
    }
    END { flush() }' "$f")
}

scan_pref_file() {
  local f=$1 line val rel
  local -a reasons=()
  while IFS= read -r line || [[ -n $line ]]; do
    val=${line#*:}; val=${val#"${val%%[![:space:]]*}"}
    case ${line,,} in
      pin-priority:*)
        [[ $val =~ ^-?[0-9]+$ ]] && (( val > 1000 )) && \
          reasons+=("Pin-Priority $val - forces these versions, even downgrades") ;;
      pin:*)
        [[ ${val,,} == version* ]] && reasons+=("pins an exact version: $val")
        [[ ${val,,} == *snapshot* ]] && reasons+=("pins to a snapshot: $val")
        if [[ $val =~ (^|[[:space:],])[na]=([^[:space:],]+) ]]; then
          rel=${BASH_REMATCH[2]}
          suite_ok "$rel" || reasons+=("pins to release '$rel' (this system is $(echo "$ALLOWED_SUITES" | paste -sd/))")
        fi ;;
    esac
  done < "$f"
  if [[ ${#reasons[@]} -gt 0 ]]; then
    local IFS=';'
    add_finding pref "$f" "" "${reasons[*]}"
  fi
}

scan_conf_file() {
  local f=$1 matches lines reasons=""
  matches=$(grep -nEi 'Default-Release|Check-Valid-Until|AllowInsecureRepositories|AllowDowngradeToInsecure|AllowUnauthenticated|Allow-Insecure|Snapshot|Acquire::(http|https|ftp)::Proxy' "$f" 2>/dev/null \
            | grep -vE '^[0-9]+:[[:space:]]*(//|#)')
  [[ -z $matches ]] && return
  lines=$(cut -d: -f1 <<< "$matches" | paste -sd' ')
  grep -qi 'Default-Release' <<< "$matches"   && reasons+="Default-Release - forces apt to prefer one (possibly old) release;"
  grep -qi 'Check-Valid-Until' <<< "$matches" && reasons+="Check-Valid-Until - lets apt accept outdated repo data;"
  grep -qiE 'Insecure|Unauthenticated' <<< "$matches" && reasons+="allows unsigned / insecure repositories;"
  grep -qi 'Snapshot' <<< "$matches"          && reasons+="snapshot setting - can freeze packages at an old date;"
  grep -qi 'Proxy' <<< "$matches"             && reasons+="proxy - can redirect or block updates;"
  add_finding conf "$f" "$lines" "${reasons%;}"
}

scan_apt() {
  local f p
  APT_FINDINGS=()
  shopt -s nullglob
  for f in "$APT_DIR"/sources.list "$APT_DIR"/sources.list.d/*.list; do
    [[ -f $f ]] && scan_list_file "$f"
  done
  for f in "$APT_DIR"/sources.list.d/*.sources; do scan_sources_file "$f"; done
  for f in "$APT_DIR"/preferences "$APT_DIR"/preferences.d/*; do
    [[ -f $f ]] && scan_pref_file "$f"
  done
  for f in "$APT_DIR"/apt.conf "$APT_DIR"/apt.conf.d/*; do
    [[ -f $f ]] && scan_conf_file "$f"
  done
  shopt -u nullglob
  while read -r p; do
    [[ -n $p ]] && add_finding hold "$p" "" "package is on hold - apt will never update it"
  done < <(apt-mark showhold 2>/dev/null)
}

finding_label() {
  local kind file lines reason
  IFS=$SEP read -r kind file lines reason <<< "$1"
  case $kind in
    hold) echo "held package: $file" ;;
    list_line|stanza) echo "$file line ${lines%%,*}" ;;
    *) echo "$file" ;;
  esac
}

draw_finding_card() {
  local rec=$1 index=$2 total=$3 kind file lines reason title action n r
  IFS=$SEP read -r kind file lines reason <<< "$rec"
  case $kind in
    list_line) title="Repository line";   action="comment out this line" ;;
    stanza)    title="Repository entry";  action="comment out this entry" ;;
    pref)      title="APT pinning file";  action="move this file to the backup folder" ;;
    conf)      title="APT config file";   action="move this file to the backup folder" ;;
    hold)      title="Held package";      action="unhold it (apt-mark unhold)" ;;
  esac

  card_header "APT Check" "$index" "$total" "$title"
  echo "  This system : $OS_PRETTY"
  echo "  Release     : $(echo "${ALLOWED_SUITES:-unknown}" | paste -sd/)"
  if [[ $kind == hold ]]; then
    echo "  Package     : $file"
  else
    echo "  File        : $file"
    echo
    echo "  ${DIM}------------------- contents -------------------${RESET}"
    case $kind in
      list_line|stanza) sed -n "${lines}p" "$file" | head -n 12 | sed 's/^/  /' ;;
      conf) for n in $lines; do printf "  %s\n" "$(sed -n "${n}p" "$file")"; done | head -n 12 ;;
      pref) grep -v '^[[:space:]]*$' "$file" | head -n 12 | sed 's/^/  /' ;;
    esac
    echo "  ${DIM}------------------------------------------------${RESET}"
  fi
  echo
  while IFS= read -r r; do
    [[ -n $r ]] && echo "  ${RED}! $r${RESET}"
  done < <(tr ';' '\n' <<< "$reason")
  echo
  echo "  ${DIM}Swiping left will $action.${RESET}"
  card_footer
}

fix_finding() {
  local kind file lines reason
  IFS=$SEP read -r kind file lines reason <<< "$1"
  if [[ $DRY_RUN -eq 1 ]]; then
    ok "[dry-run] would fix: $(finding_label "$1")"
    log "Would fix APT finding: $(finding_label "$1") - $reason"
    return
  fi
  case $kind in
    list_line|stanza)
      backup_file "$file"
      sed -i "${lines}s/^/# disabled by cp-harden: /" "$file" \
        && ok "Commented out $(finding_label "$1")" ;;
    pref|conf)
      stash_file "$file" && ok "Moved $file to $BACKUP_SESSION$file" ;;
    hold)
      apt-mark unhold "$file" >/dev/null && ok "Unheld $file" ;;
  esac
  log "Fixed APT finding: $(finding_label "$1") - $reason"
}

apt_check() {
  local -a decisions=() to_fix=()
  local i ans
  SWIPE_LEFT="DISABLE"; SWIPE_RIGHT="KEEP"

  load_release_info
  clear
  info "Scanning /etc/apt for anything locking this system to an old release..."
  scan_apt

  if [[ ${#APT_FINDINGS[@]} -eq 0 ]]; then
    ok "No problems found in APT sources, pinning or config."
    info "Release detected: $OS_PRETTY ($(echo "${ALLOWED_SUITES:-unknown}" | paste -sd/))"
    pause; return
  fi

  swipe_engine APT_FINDINGS decisions draw_finding_card finding_label
  review_decisions APT_FINDINGS decisions to_fix finding_label

  if [[ ${#to_fix[@]} -eq 0 ]]; then
    info "Nothing marked to disable."; pause; return
  fi
  if ! confirm_yes "Disable ${#to_fix[@]} item(s)? Originals are backed up first."; then
    info "Cancelled. Nothing was changed."; pause; return
  fi

  # Work backwards so line numbers in the same file stay valid.
  for (( i = ${#to_fix[@]} - 1; i >= 0; i-- )); do
    fix_finding "${to_fix[i]}"
  done
  [[ $DRY_RUN -eq 0 && -n $BACKUP_SESSION ]] && info "Backups are in $BACKUP_SESSION"

  echo
  warn "If no repository lines for your release are left, add the official ones back"
  warn "(on Mint: Software Sources > Restore default settings)."
  read -rp "Run apt-get update now to test the sources? [Y/n] " ans
  if [[ $ans != [nN]* ]]; then
    if [[ $DRY_RUN -eq 1 ]]; then
      ok "[dry-run] would run: apt-get update"
    else
      apt-get update
    fi
  fi
  echo
  pause
}

# =====================================================================
#  6) Password & login policy checks
# =====================================================================
check_login_defs() {
  local pair key want cur bad
  for pair in "PASS_MAX_DAYS:$PASS_MAX" "PASS_MIN_DAYS:$PASS_MIN" "PASS_WARN_AGE:$PASS_WARN"; do
    key=${pair%%:*}; want=${pair#*:}
    cur=$(awk -v k="$key" '$1 == k {v = $2} END {print v}' /etc/login.defs 2>/dev/null)
    bad=0
    if [[ ! $cur =~ ^[0-9]+$ ]]; then bad=1
    elif [[ $key == PASS_MAX_DAYS ]] && (( cur > want )); then bad=1
    elif [[ $key != PASS_MAX_DAYS ]] && (( cur < want )); then bad=1
    fi
    (( bad )) && add_issue "Password policy" "$key is ${cur:-not set}" \
      "/etc/login.defs: $key should be $want."$'\n'"This only applies to NEW users - the next check covers existing ones." \
      "" "set $key $want in /etc/login.defs" fix_login_defs "$key$SEP$want"
  done
}
fix_login_defs() {
  local key val
  IFS=$SEP read -r key val <<< "$1"
  set_kv /etc/login.defs "$key" "$(printf '%s\t%s' "$key" "$val")"
}

check_password_aging() {
  local -a bad=()
  local u max
  [[ -r /etc/shadow ]] || return
  for u in $(human_users); do
    max=$(awk -F: -v u="$u" '$1 == u {print $5}' /etc/shadow 2>/dev/null)
    [[ -z $max || ! $max =~ ^[0-9]+$ ]] && max=99999
    (( max > PASS_MAX )) && bad+=("$u")
  done
  (( ${#bad[@]} )) && add_issue "Password policy" "${#bad[@]} user(s) have no password expiry" \
    "These users' passwords never expire (or expire after more than $PASS_MAX days):"$'\n'"  ${bad[*]}" \
    "" "run chage -M $PASS_MAX -m $PASS_MIN -W $PASS_WARN for each of them" fix_password_aging "${bad[*]}"
}
fix_password_aging() {
  local u rc=0
  backup_file /etc/shadow
  for u in $1; do chage -M "$PASS_MAX" -m "$PASS_MIN" -W "$PASS_WARN" "$u" || rc=1; done
  return $rc
}

check_nullok() {
  local f
  for f in /etc/pam.d/common-auth /etc/pam.d/common-password; do
    [[ -f $f ]] || continue
    grep -Eq '^[[:space:]]*[^#].*[[:space:]]nullok' "$f" && add_issue "Password policy" "nullok in $(basename "$f")" \
      "$f has 'nullok', which lets accounts with an EMPTY password log in."$'\n\n'"$(grep -n 'nullok' "$f" | grep -v '^[0-9]*:[[:space:]]*#')" \
      "Any account that really has no password can't log in after this - set passwords first." \
      "remove nullok from $f" fix_nullok "$f"
  done
}
fix_nullok() {
  backup_file "$1"
  sed -i -E '/^[[:space:]]*#/!s/[[:space:]]+nullok(_secure)?\b//g' "$1"
}

check_pwquality() {
  local f=/etc/security/pwquality.conf pamline kv k want cur
  local -a bad=()
  [[ -f /etc/pam.d/common-password ]] || return
  if ! grep -Eqs '^[^#]*pam_(pwquality|cracklib)\.so' /etc/pam.d/common-password; then
    add_issue "Password policy" "No password complexity rules" \
      "pam_pwquality isn't used in /etc/pam.d/common-password, so any password is accepted." \
      "" "install libpam-pwquality and set: ${PWQ_WANT[*]}" fix_install_pwquality
    return
  fi
  grep -Eqs '^[^#]*pam_pwquality\.so' /etc/pam.d/common-password || return   # cracklib: leave it
  for kv in "${PWQ_WANT[@]}"; do
    k=${kv%%=*}; want=${kv#*=}
    cur=$(awk -F= -v k="$k" '/^[[:space:]]*#/ {next}
          {key = $1; gsub(/[[:space:]]/, "", key); if (key == k) {v = $2; gsub(/[[:space:]]/, "", v)}}
          END {print v}' "$f" 2>/dev/null)
    if [[ ! $cur =~ ^-?[0-9]+$ ]] || { [[ $k == minlen ]] && (( cur < want )); } || { [[ $k != minlen ]] && (( cur > want )); }; then
      bad+=("$k is ${cur:-not set} (want $want)")
    fi
  done
  pamline=$(grep -E '^[^#]*pam_pwquality\.so' /etc/pam.d/common-password | head -n 1)
  [[ $pamline =~ (minlen|[ulod]credit)= ]] && bad+=("the PAM line overrides the settings: $pamline")
  (( ${#bad[@]} )) && add_issue "Password policy" "Weak password complexity settings" \
    "$f:"$'\n'"$(printf '  %s\n' "${bad[@]}")" \
    "" "set ${PWQ_WANT[*]} in $f" fix_pwquality_conf
}
fix_install_pwquality() { apt_install libpam-pwquality && fix_pwquality_conf; }
fix_pwquality_conf() {
  local kv
  for kv in "${PWQ_WANT[@]}"; do
    set_kv /etc/security/pwquality.conf "${kv%%=*}" "${kv%%=*} = ${kv#*=}"
  done
  backup_file /etc/pam.d/common-password
  sed -i -E '/pam_pwquality\.so/ s/[[:space:]]+(minlen|[ulod]credit)=-?[0-9]+//g' /etc/pam.d/common-password
}

check_pw_history() {
  local line
  line=$(grep -E '^[^#]*pam_unix\.so' /etc/pam.d/common-password 2>/dev/null | head -n 1)
  [[ -z $line ]] && return
  if [[ ! $line =~ remember=([0-9]+) ]] || (( BASH_REMATCH[1] < 5 )); then
    add_issue "Password policy" "No password history" \
      "Users can reuse their old passwords. The pam_unix line in /etc/pam.d/common-password:"$'\n'"  $line" \
      "" "add remember=5 to that line" fix_pw_history
  fi
}
fix_pw_history() {
  backup_file /etc/pam.d/common-password
  [[ -e /etc/security/opasswd ]] || { touch /etc/security/opasswd && chmod 600 /etc/security/opasswd; }
  sed -i -E '/^[^#]*pam_unix\.so/ { s/[[:space:]]+remember=[0-9]+//; s/[[:space:]]*$/ remember=5/ }' /etc/pam.d/common-password
}

check_lockout() {
  [[ -f /etc/pam.d/common-auth ]] || return
  grep -Eqs '^[^#]*pam_(faillock|tally2)\.so' /etc/pam.d/common-auth && return
  add_issue "Password policy" "No account lockout" \
    "Nothing locks an account after too many wrong passwords (pam_faillock isn't set up)." \
    "A mistake in PAM can lock EVERYONE out, so the script won't edit this for you." \
    "" fix_manual "set up pam_faillock by hand - see artificiale/linux/checklist.md section 3 (keep a root terminal open while testing)"
}

check_empty_passwords() {
  local u
  while read -r u; do
    [[ -z $u ]] && continue
    add_issue "Accounts" "$u has NO password" \
      "Anyone can log in as $u without a password." \
      "If the README gives this user a password, use that one." \
      "ask you for a new password for $u (runs passwd)" fix_set_password "$u"
  done < <(awk -F: '$2 == "" {print $1}' /etc/shadow 2>/dev/null)
}
fix_set_password() { echo "New password for $1:"; passwd "$1"; }

check_root_locked() {
  local pw
  pw=$(awk -F: '$1 == "root" {print $2}' /etc/shadow 2>/dev/null)
  [[ -z $pw && ! -r /etc/shadow ]] && return
  [[ $pw == '!'* || $pw == '*'* ]] && return
  if [[ -n ${SUDO_USER:-} ]]; then
    add_issue "Accounts" "root account can log in" \
      "root has a usable password. Admins should use sudo instead." \
      "Make sure your own account can use sudo before locking root (you ran this with sudo, so it can)." \
      "lock root's password (passwd -l root)" fix_lock_root
  else
    add_issue "Accounts" "root account can log in" "root has a usable password." "" \
      "" fix_manual "log in as an admin user, check 'sudo -v' works, then run: sudo passwd -l root"
  fi
}
fix_lock_root() { passwd -l root >/dev/null; }

lightdm_guest_setting() {
  lightdm_files | xargs -r grep -hE '^[[:space:]]*allow-guest[[:space:]]*=' 2>/dev/null | tail -n 1 | cut -d= -f2 | tr -d '[:space:]'
}

lightdm_files() {
  local f
  for f in /usr/share/lightdm/lightdm.conf.d/*.conf /etc/lightdm/lightdm.conf.d/*.conf /etc/lightdm/lightdm.conf; do
    [[ -f $f ]] && echo "$f"
  done
}

check_login_screen() {
  local last f n line
  if [[ -d /etc/lightdm ]]; then
    last=$(lightdm_guest_setting)
    [[ ${last,,} != false ]] && add_issue "Accounts" "Guest login allowed" \
      "LightDM allow-guest is '${last:-not set (defaults to allowed)}'." \
      "Takes effect after a reboot / log out - don't restart lightdm while logged in." \
      "set allow-guest=false in /etc/lightdm/lightdm.conf" fix_guest
    while IFS=: read -r f n line; do
      [[ -z $f ]] && continue
      add_issue "Accounts" "Automatic login is on" \
        "File: $f"$'\n'"Line $n: $line"$'\n\n'"The computer logs someone in without a password at boot." \
        "" "comment out this line" fix_comment "$f$SEP$n"
    done < <(lightdm_files | xargs -r grep -HnE '^[[:space:]]*autologin-user[[:space:]]*=[[:space:]]*[^[:space:]]' 2>/dev/null)
  fi
  f=/etc/gdm3/custom.conf
  if [[ -f $f ]] && grep -Eqi '^[[:space:]]*(AutomaticLoginEnable|TimedLoginEnable)[[:space:]]*=[[:space:]]*true' "$f"; then
    add_issue "Accounts" "Automatic login is on (GDM)" \
      "$f:"$'\n'"$(grep -Ei '^[[:space:]]*(AutomaticLogin|TimedLogin)' "$f")" \
      "" "set AutomaticLoginEnable and TimedLoginEnable to false" fix_gdm_autologin
  fi
}
fix_guest() {
  local f
  while read -r f; do
    if grep -Eqi '^[[:space:]]*allow-guest[[:space:]]*=[[:space:]]*true' "$f"; then
      backup_file "$f"
      sed -i -E 's/^([[:space:]]*allow-guest[[:space:]]*=[[:space:]]*)true/\1false/I' "$f"
    fi
  done < <(lightdm_files)
  local now
  now=$(lightdm_guest_setting)
  if [[ ${now,,} != false ]]; then
    backup_file /etc/lightdm/lightdm.conf
    printf '\n[Seat:*]\nallow-guest=false\n' >> /etc/lightdm/lightdm.conf
  fi
}
fix_gdm_autologin() {
  backup_file /etc/gdm3/custom.conf
  sed -i -E 's/^([[:space:]]*(AutomaticLoginEnable|TimedLoginEnable)[[:space:]]*=[[:space:]]*).*/\1false/I' /etc/gdm3/custom.conf
}

POLICY_CHECKS=(check_empty_passwords check_root_locked check_login_screen check_login_defs
               check_password_aging check_nullok check_pwquality check_pw_history check_lockout)

# =====================================================================
#  7) Firewall, updates & kernel checks
# =====================================================================
check_pending_updates() {
  local count fresh
  count=$(apt list --upgradable 2>/dev/null | grep -c 'upgradable from')
  fresh=$(find /var/lib/apt/lists -maxdepth 1 -name '*Packages*' -mmin -1440 2>/dev/null | head -n 1)
  if (( count > 0 )) || [[ -z $fresh ]]; then
    add_issue "Updates" "Updates not installed" \
      "$count package(s) can be upgraded$([[ -z $fresh ]] && echo " - and the package lists are over a day old, so probably more")." \
      "Run the APT repo check first if updates fail. This can take 10+ minutes." \
      "run apt-get update && apt-get upgrade" fix_updates
  fi
}
fix_updates() {
  apt-get update && DEBIAN_FRONTEND=noninteractive apt-get -y -o Dpkg::Options::=--force-confold upgrade
}

check_auto_updates() {
  local dump upl uu
  dump=$(apt-config dump 2>/dev/null)
  upl=$(sed -n 's/^APT::Periodic::Update-Package-Lists "\(.*\)";$/\1/p' <<< "$dump" | tail -n 1)
  uu=$(sed -n 's/^APT::Periodic::Unattended-Upgrade "\(.*\)";$/\1/p' <<< "$dump" | tail -n 1)
  if [[ $upl != 1 || $uu != 1 ]] || ! pkg_installed unattended-upgrades; then
    add_issue "Updates" "Automatic updates are off" \
      "Update-Package-Lists = ${upl:-not set}, Unattended-Upgrade = ${uu:-not set} (both should be 1)."$'\n'"unattended-upgrades installed: $(pkg_installed unattended-upgrades && echo yes || echo no)" \
      "On Mint, ALSO turn on Update Manager > Edit > Preferences > Automation."$'\n'"In the GUI: Software & Updates > Updates > check daily, install security updates automatically." \
      "install unattended-upgrades and set both to 1 in /etc/apt/apt.conf.d/20auto-upgrades" fix_auto_updates
  fi
}
fix_auto_updates() {
  local f g=/etc/apt/apt.conf.d/20auto-upgrades
  pkg_installed unattended-upgrades || apt_install unattended-upgrades || return 1
  for f in /etc/apt/apt.conf /etc/apt/apt.conf.d/*; do
    [[ -f $f && $f != "$g" ]] || continue
    if grep -Eq '^[[:space:]]*APT::Periodic::(Update-Package-Lists|Unattended-Upgrade)' "$f"; then
      backup_file "$f"
      sed -i -E 's#^([[:space:]]*APT::Periodic::(Update-Package-Lists|Unattended-Upgrade))#// disabled by cp-harden: \1#' "$f"
    fi
  done
  backup_file "$g"
  printf 'APT::Periodic::Update-Package-Lists "1";\nAPT::Periodic::Unattended-Upgrade "1";\n' > "$g"
}

check_ufw() {
  local status
  if ! command -v ufw >/dev/null 2>&1; then
    add_issue "Firewall" "Firewall (ufw) is not installed" "No ufw on this system." \
      "If SSH or a web server is required, the script will ask before blocking it." \
      "install ufw, deny incoming, allow outgoing, logging on, enable" fix_ufw
    return
  fi
  status=$(ufw status verbose 2>/dev/null)
  local -a bad=()
  grep -q 'Status: active' <<< "$status" || bad+=("Firewall is OFF")
  grep -q 'allow (incoming)' <<< "$status" && bad+=("Default policy ALLOWS all incoming traffic")
  grep -q 'Logging: off' <<< "$status" && bad+=("Logging is off")
  (( ${#bad[@]} )) && add_issue "Firewall" "Firewall not set up" \
    "$(printf '%s\n' "${bad[@]}")" \
    "If SSH or a web server is required, the script will ask before blocking it." \
    "deny incoming, allow outgoing, logging on, enable ufw" fix_ufw
}
fix_ufw() {
  local a svc
  command -v ufw >/dev/null 2>&1 || apt_install ufw || return 1
  if systemctl is-active -q ssh 2>/dev/null || systemctl is-active -q sshd 2>/dev/null; then
    read -rp "SSH is running. Allow SSH through the firewall? (yes if the README needs SSH) [Y/n] " a
    [[ $a == [nN]* ]] || ufw allow 22/tcp >/dev/null
  fi
  for svc in apache2 nginx lighttpd; do
    if systemctl is-active -q "$svc" 2>/dev/null; then
      read -rp "$svc is running. Allow web traffic (80/443)? (yes if the README needs it) [Y/n] " a
      [[ $a == [nN]* ]] || { ufw allow 80/tcp >/dev/null; ufw allow 443/tcp >/dev/null; }
      break
    fi
  done
  ufw default deny incoming && ufw default allow outgoing && ufw logging on && ufw --force enable
}

SYSCTL_WANT=(
  net.ipv4.tcp_syncookies=1
  net.ipv4.conf.all.accept_redirects=0
  net.ipv4.conf.default.accept_redirects=0
  net.ipv4.conf.all.secure_redirects=0
  net.ipv4.conf.all.send_redirects=0
  net.ipv4.conf.default.send_redirects=0
  net.ipv4.conf.all.accept_source_route=0
  net.ipv4.conf.default.accept_source_route=0
  net.ipv4.conf.all.rp_filter=1
  net.ipv4.conf.all.log_martians=1
  net.ipv4.icmp_echo_ignore_broadcasts=1
  net.ipv6.conf.all.accept_redirects=0
  kernel.randomize_va_space=2
  fs.suid_dumpable=0
  fs.protected_hardlinks=1
  fs.protected_symlinks=1
)

# sysctl_problems key=value...  -> prints one line per key that is wrong now or set wrong in a file
sysctl_problems() {
  local kv k v cur f fv
  for kv in "$@"; do
    k=${kv%%=*}; v=${kv#*=}
    cur=$(sysctl -n "$k" 2>/dev/null | tr -d '[:space:]')
    [[ -z $cur ]] && continue
    if [[ $cur != "$v" ]]; then
      echo "$k = $cur (should be $v)"
      continue
    fi
    for f in /etc/sysctl.conf /etc/sysctl.d/*.conf; do
      [[ -f $f ]] || continue
      fv=$(grep -E "^[[:space:]]*${k//./\\.}[[:space:]]*=" "$f" 2>/dev/null | tail -n 1 | cut -d= -f2 | tr -d '[:space:]')
      [[ -n $fv && $fv != "$v" ]] && { echo "$k = $fv in $f (applies after reboot, should be $v)"; break; }
    done
  done
}
check_sysctl() {
  local problems
  problems=$(sysctl_problems "${SYSCTL_WANT[@]}")
  [[ -n $problems ]] && add_issue "Kernel" "$(wc -l <<< "$problems") kernel network/security setting(s)" \
    "$problems" "" "set them in /etc/sysctl.conf and apply now" fix_sysctl "${SYSCTL_WANT[*]}"
  problems=$(sysctl_problems net.ipv4.ip_forward=0)
  [[ -n $problems ]] && add_issue "Kernel" "IP forwarding is on" \
    "$problems"$'\n'"The computer is acting like a router." \
    "Keep it on ONLY if the README says this machine is a router / VPN / Docker host." \
    "set net.ipv4.ip_forward = 0" fix_sysctl "net.ipv4.ip_forward=0"
}
fix_sysctl() {
  local kv k v f
  for kv in $1; do
    k=${kv%%=*}; v=${kv#*=}
    for f in /etc/sysctl.d/*.conf; do
      [[ -f $f && ! -L $f ]] || continue
      if grep -Eq "^[[:space:]]*${k//./\\.}[[:space:]]*=" "$f"; then
        backup_file "$f"
        sed -i -E "s/^([[:space:]]*${k//./\\.}[[:space:]]*=)/# disabled by cp-harden: \1/" "$f"
      fi
    done
    set_kv /etc/sysctl.conf "$k" "$k = $v"
    sysctl -w "$k=$v" >/dev/null 2>&1 || warn "Couldn't apply $k right now (it will apply after a reboot)"
  done
}

check_apparmor() {
  if command -v aa-enabled >/dev/null 2>&1 && aa-enabled -q 2>/dev/null; then return; fi
  add_issue "System" "AppArmor is not running" \
    "AppArmor limits what programs can do if they get hacked." \
    "" "install apparmor and enable its service" fix_apparmor
}
fix_apparmor() {
  pkg_installed apparmor || apt_install apparmor apparmor-utils || return 1
  systemctl enable --now apparmor
}

check_auditd() {
  pkg_installed auditd && systemctl is-active -q auditd 2>/dev/null && return
  add_issue "System" "auditd is not running" \
    "auditd records security events (logins, sudo use, file changes)." \
    "" "install auditd and enable it" fix_auditd
}
fix_auditd() {
  pkg_installed auditd || apt_install auditd || return 1
  systemctl enable --now auditd
}

check_ctrl_alt_del() {
  [[ $(systemctl is-enabled ctrl-alt-del.target 2>/dev/null) == masked ]] && return
  add_issue "System" "Ctrl+Alt+Del reboots the computer" \
    "Anyone at the keyboard can reboot without logging in." \
    "" "mask ctrl-alt-del.target" fix_ctrl_alt_del
}
fix_ctrl_alt_del() { systemctl mask ctrl-alt-del.target >/dev/null 2>&1; }

SYSTEM_CHECKS=(check_pending_updates check_auto_updates check_ufw check_sysctl
               check_apparmor check_auditd check_ctrl_alt_del)

# =====================================================================
#  8) Services & SSH checks
# =====================================================================
RISKY_SERVICES=(
  "apache2|Apache web server" "nginx|nginx web server" "lighttpd|lighttpd web server"
  "vsftpd|FTP server" "pure-ftpd|FTP server" "proftpd|FTP server" "tftpd-hpa|TFTP server"
  "xinetd|Legacy super-server (telnet/ftp)" "inetd|Legacy super-server (telnet/ftp)"
  "openbsd-inetd|Legacy super-server (telnet/ftp)"
  "smbd|Samba file sharing" "nmbd|Samba NetBIOS" "nfs-server|NFS file sharing" "rpcbind|RPC (used by NFS)"
  "snmpd|SNMP agent" "rsync|rsync file-copy server" "squid|Proxy server"
  "postfix|Mail server" "exim4|Mail server" "sendmail|Mail server" "dovecot|Mail (IMAP/POP3) server"
  "bind9|DNS server" "named|DNS server" "isc-dhcp-server|DHCP server"
  "mysql|Database server" "mariadb|Database server" "postgresql|Database server"
  "x11vnc|VNC remote desktop" "xrdp|RDP remote desktop" "vncserver-x11-serviced|VNC remote desktop"
  "cups|Printing service" "cups-browsed|Printer discovery" "avahi-daemon|Network discovery (zeroconf)"
)

check_risky_services() {
  local entry unit desc
  for entry in "${RISKY_SERVICES[@]}"; do
    unit=${entry%%|*}; desc=${entry#*|}
    systemctl is-active -q "$unit" 2>/dev/null || continue
    add_issue "Services" "$unit is running" \
      "$desc"$'\n'"Enabled at boot: $(systemctl is-enabled "$unit" 2>/dev/null)" \
      "Check the README - if this is a required service, KEEP it and secure it instead." \
      "stop it and disable it at boot (systemctl disable --now $unit)" fix_disable_unit "$unit"
  done
}

# lowercase name from 'sshd -T' | proper name | wanted value | rule (eq / max)
SSH_WANT=(
  "permitrootlogin|PermitRootLogin|no|eq"
  "permitemptypasswords|PermitEmptyPasswords|no|eq"
  "x11forwarding|X11Forwarding|no|eq"
  "hostbasedauthentication|HostbasedAuthentication|no|eq"
  "ignorerhosts|IgnoreRhosts|yes|eq"
  "permituserenvironment|PermitUserEnvironment|no|eq"
  "maxauthtries|MaxAuthTries|3|max"
  "logingracetime|LoginGraceTime|60|max"
)

check_ssh_config() {
  local sshd=/usr/sbin/sshd cfg entry low name want rule cur
  local -a bad=() fixes=()
  [[ -x $sshd && $EUID -eq 0 ]] || return
  [[ -d /run/sshd ]] || mkdir -p /run/sshd 2>/dev/null
  if ! cfg=$("$sshd" -T 2>/dev/null); then
    add_issue "SSH" "Couldn't read the SSH config" "'sshd -T' failed - the config may have an error." "" \
      "" fix_manual "run 'sudo sshd -t' to see the error in /etc/ssh/sshd_config"
    return
  fi
  for entry in "${SSH_WANT[@]}"; do
    IFS='|' read -r low name want rule <<< "$entry"
    cur=$(awk -v k="$low" '$1 == k {print $2; exit}' <<< "$cfg")
    [[ -z $cur ]] && continue
    if [[ $rule == eq && ${cur,,} != "$want" ]] || [[ $rule == max && $cur =~ ^[0-9]+$ && $cur -gt $want ]]; then
      bad+=("$name is $cur (should be $want)")
      fixes+=("$name $want")
    fi
  done
  (( ${#bad[@]} )) && add_issue "SSH" "${#bad[@]} insecure SSH setting(s)" \
    "$(printf '%s\n' "${bad[@]}")" \
    "If SSH isn't required at all, removing openssh-server (App Swipe) is better."$'\n'"PasswordAuthentication is left alone - change it only if the README says keys only." \
    "update /etc/ssh/sshd_config, check it with sshd -t, restart ssh" fix_ssh "$(printf '%s\n' "${fixes[@]}")"
}
fix_ssh() {
  local pair key f g found
  local -a files=(/etc/ssh/sshd_config)
  for g in /etc/ssh/sshd_config.d/*.conf; do [[ -f $g ]] && files+=("$g"); done
  for f in "${files[@]}"; do backup_file "$f"; done
  while IFS= read -r pair; do
    [[ -z $pair ]] && continue
    key=${pair%% *}; found=0
    for f in "${files[@]}"; do
      if grep -Eiq "^[[:space:]]*${key}[[:space:]]" "$f"; then
        sed -i -E "s/^[[:space:]]*${key}[[:space:]].*/${pair}/I" "$f"
        found=1
      fi
    done
    # sshd uses the FIRST value it sees, so new settings go at the top
    (( found )) || sed -i "1i ${pair}" /etc/ssh/sshd_config
  done <<< "$1"
  if ! /usr/sbin/sshd -t; then
    err "sshd -t found a problem - putting the old config back"
    for f in "${files[@]}"; do restore_file "$f"; done
    return 1
  fi
  if systemctl is-active -q ssh 2>/dev/null; then systemctl restart ssh; fi
  return 0
}

check_authorized_keys() {
  local entry user home f keys
  while IFS= read -r entry; do
    user=${entry%%:*}; home=${entry#*:}
    for f in "$home/.ssh/authorized_keys" "$home/.ssh/authorized_keys2"; do
      [[ -s $f ]] || continue
      keys=$(grep -Ev '^[[:space:]]*(#|$)' "$f" | awk '{print "  " $1 "  ..." substr($2, length($2) - 11) "  " $3}')
      [[ -z $keys ]] && continue
      add_issue "SSH" "SSH keys for $user" \
        "File: $f"$'\n'"$(wc -l <<< "$keys") key(s) let someone log in as $user without a password:"$'\n'"$keys" \
        "Keep it only if the README says this user logs in with a key." \
        "move the file to the backup folder" fix_stash "$f"
    done
  done < <(user_homes)
}

SERVICE_CHECKS=(check_risky_services check_ssh_config check_authorized_keys)

# =====================================================================
#  9) Backdoors & permissions checks
# =====================================================================
check_cron() {
  local f n line content
  build_owned_cache
  for f in /var/spool/cron/crontabs/*; do
    [[ -f $f ]] || continue
    content=$(grep -Ev '^[[:space:]]*(#|$)' "$f")
    [[ -z $content ]] && continue
    add_issue "Backdoors" "Crontab for user $(basename "$f")" \
      "Scheduled commands that run as $(basename "$f"):"$'\n'"$content" \
      "Keep it if the README mentions this scheduled task." \
      "move this crontab to the backup folder" fix_stash "$f"
  done
  if [[ -f /etc/crontab ]]; then
    n=0
    while IFS= read -r line || [[ -n $line ]]; do
      ((n++))
      [[ $line =~ ^[[:space:]]*(#|$) || $line =~ ^[A-Za-z_]+= || $line == *run-parts* ]] && continue
      add_issue "Backdoors" "Extra line in /etc/crontab" \
        "Line $n: $line" "Keep it if the README mentions this scheduled task." \
        "comment out this line" fix_comment "/etc/crontab$SEP$n"
    done < /etc/crontab
  fi
  while IFS= read -r f; do
    [[ -z $f || $(basename "$f") == .placeholder ]] && continue
    add_issue "Backdoors" "Unknown cron job $(basename "$f")" \
      "File: $f (not from any installed package)"$'\n\n'"$(grep -Ev '^[[:space:]]*(#|$)' "$f" | head -n 10)" \
      "Keep it if the README mentions this scheduled task." \
      "move it to the backup folder" fix_stash "$f"
  done < <(find /etc/cron.d /etc/cron.hourly /etc/cron.daily /etc/cron.weekly /etc/cron.monthly /etc/cron.yearly \
             -maxdepth 1 -type f 2>/dev/null | filter_unowned)
}

check_systemd_units() {
  local f unit state
  build_owned_cache
  while IFS= read -r f; do
    [[ -z $f ]] && continue
    unit=$(basename "$f")
    [[ $unit == snap.* || $unit == snap-* ]] && continue
    state="$(systemctl is-enabled "$unit" 2>/dev/null), $(systemctl is-active "$unit" 2>/dev/null)"
    add_issue "Backdoors" "Unknown service $unit" \
      "File: $f (not from any installed package)"$'\n'"State: $state"$'\n\n'"$(grep -E '^(Description|ExecStart|ExecStartPre|User|OnCalendar|ListenStream)=' "$f" | head -n 8)" \
      "Keep it if the README mentions this service / it's part of the required setup." \
      "stop and disable it, then move the file to the backup folder" fix_unit "$f"
  done < <(find /etc/systemd/system /etc/systemd/user /usr/lib/systemd/system /usr/lib/systemd/user \
             /usr/local/lib/systemd/system -maxdepth 1 -type f \
             \( -name '*.service' -o -name '*.timer' -o -name '*.socket' -o -name '*.path' \) 2>/dev/null \
           | xargs -r readlink -f | sort -u | filter_unowned)
}
fix_unit() {
  local unit
  unit=$(basename "$1")
  systemctl disable --now "$unit" >/dev/null 2>&1
  stash_file "$1" && systemctl daemon-reload
}

check_rc_local() {
  local content
  [[ -f /etc/rc.local ]] || return
  content=$(grep -Ev '^[[:space:]]*(#|$|exit 0)' /etc/rc.local)
  [[ -z $content ]] && return
  add_issue "Backdoors" "/etc/rc.local runs commands at boot" "$content" "" \
    "move /etc/rc.local to the backup folder" fix_stash /etc/rc.local
}

check_ld_preload() {
  [[ -s /etc/ld.so.preload ]] || return
  add_issue "Backdoors" "/etc/ld.so.preload is set" \
    "This loads a library into EVERY program (a common rootkit trick):"$'\n'"$(cat /etc/ld.so.preload)" \
    "" "move /etc/ld.so.preload to the backup folder" fix_stash /etc/ld.so.preload
}

check_hosts() {
  local n=0 line
  [[ -f /etc/hosts ]] || return
  while IFS= read -r line || [[ -n $line ]]; do
    ((n++))
    [[ $line =~ ^[[:space:]]*(#|$) ]] && continue
    [[ $line =~ ^[[:space:]]*(127\.0\.0\.1|127\.0\.1\.1|::1|fe00::[0-9]*|ff0[0-9]::[0-9]*)[[:space:]] ]] && continue
    add_issue "Backdoors" "Extra entry in /etc/hosts" \
      "Line $n: $line"$'\n\n'"This sends those names to that IP address (can block updates or fake websites)." \
      "Keep it if the README needs it (e.g. a local server name)." \
      "comment out this line" fix_comment "/etc/hosts$SEP$n"
  done < /etc/hosts
}

SHELL_SUSPICIOUS='(^|[^[:alnum:]_])(nc|ncat|netcat|socat)([^[:alnum:]_]|$)|/dev/(tcp|udp)/|base64 +(-d|--decode)|(curl|wget)[^|]*\|[[:space:]]*(ba|z|da)?sh|LD_PRELOAD|python[0-9.]* +-c|perl +-e|mkfifo'
DEFAULT_ALIASES=" ls grep fgrep egrep ll la l alert dir vdir "

check_shell_rc() {
  local f n line name entry home g
  local -a files=(/etc/bash.bashrc /etc/profile /etc/environment /etc/zsh/zshrc)
  build_owned_cache
  while IFS= read -r g; do files+=("$g"); done < <(find /etc/profile.d -maxdepth 1 -type f 2>/dev/null | filter_unowned)
  while IFS= read -r entry; do
    home=${entry#*:}
    for g in .bashrc .bash_aliases .profile .bash_profile .bash_login .bash_logout .zshrc; do files+=("$home/$g"); done
  done < <(user_homes)

  for f in "${files[@]}"; do
    [[ -f $f ]] || continue
    while IFS=: read -r n line; do
      [[ -z $n ]] && continue
      add_issue "Backdoors" "Suspicious command in $(basename "$f")" \
        "File: $f"$'\n'"Line $n: $line" \
        "Runs every time someone opens a terminal / logs in." \
        "comment out this line" fix_comment "$f$SEP$n"
    done < <(grep -nE "$SHELL_SUSPICIOUS" "$f" 2>/dev/null | grep -vE '^[0-9]+:[[:space:]]*#')
    while IFS=: read -r n line; do
      [[ -z $n ]] && continue
      name=$(sed -E 's/^[[:space:]]*alias[[:space:]]+([^=]+)=.*/\1/' <<< "$line")
      [[ $DEFAULT_ALIASES == *" $name "* ]] && continue
      add_issue "Backdoors" "Alias '$name' in $(basename "$f")" \
        "File: $f"$'\n'"Line $n: $line"$'\n\n'"Aliases can make normal commands (sudo, ls, apt...) do something else." \
        "" "comment out this line" fix_comment "$f$SEP$n"
    done < <(grep -nE '^[[:space:]]*alias[[:space:]]+[^=]+=' "$f" 2>/dev/null)
  done
}

GTFO_SUID=" bash sh dash zsh ksh csh fish find vim vim.basic vim.tiny vi nano less more cp mv python python2 python3 perl ruby php lua node awk gawk mawk tar zip unzip env tee nc nc.traditional nc.openbsd ncat netcat socat wget curl git docker head tail cat base64 dd chmod chown openssl xxd strace gdb taskset nice timeout busybox nmap rsync sed ed "

check_suid() {
  local f owned why
  build_owned_cache
  owned=$(find / -xdev -type f -perm -4000 2>/dev/null | sort)
  [[ -z $owned ]] && return
  local unowned
  unowned=$(filter_unowned <<< "$owned")
  while IFS= read -r f; do
    [[ -z $f ]] && continue
    why=""
    grep -qxF "$f" <<< "$unowned" && why="Not from any installed package - probably planted."
    [[ $GTFO_SUID == *" $(basename "$f") "* ]] && why+="${why:+ }$(basename "$f") with SUID lets any user become root."
    [[ -z $why ]] && continue
    add_issue "Backdoors" "SUID on $(basename "$f")" \
      "File: $f"$'\n'"$(ls -l "$f")"$'\n\n'"$why" \
      "" "remove the SUID bit (chmod u-s)" fix_suid "$f"
  done <<< "$owned"
}
fix_suid() { chmod u-s "$1"; }

BAD_PORTS=" 1234 1337 4444 4445 5555 6666 6667 9001 12345 31337 54321 "
SUSPICIOUS_PROCS='^(nc|nc\.traditional|nc\.openbsd|netcat|ncat|socat|python[0-9.]*|perl|ruby|php[0-9.]*|bash|sh|dash|zsh|busybox|telnetd|in\.telnetd)$'

check_listeners() {
  local netid state local_addr proc name pid port exe why
  local -A seen=()
  command -v ss >/dev/null 2>&1 || return
  build_owned_cache
  while read -r netid state _ _ local_addr _ proc; do
    name=$(sed -nE 's/.*\(\("([^"]+)",pid=([0-9]+).*/\1/p' <<< "$proc")
    pid=$(sed -nE 's/.*\(\("([^"]+)",pid=([0-9]+).*/\2/p' <<< "$proc")
    [[ -z $pid || -n ${seen[$pid]:-} ]] && continue
    port=${local_addr##*:}
    exe=$(readlink -f "/proc/$pid/exe" 2>/dev/null)
    why=""
    [[ $name =~ $SUSPICIOUS_PROCS ]] && why="'$name' listening on the network is a classic backdoor / reverse shell."
    [[ $BAD_PORTS == *" $port "* ]] && why+="${why:+ }Port $port is commonly used by backdoors."
    [[ -n $exe && $exe != /snap/* && -n $(filter_unowned <<< "$exe") ]] && why+="${why:+ }Program isn't from any installed package."
    [[ -z $why ]] && continue
    seen[$pid]=1
    add_issue "Backdoors" "$name listening on port $port" \
      "$netid $local_addr  (pid $pid)"$'\n'"Program : ${exe:-?}"$'\n'"Command : $(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null | cut -c1-80)"$'\n'"Parent  : $(ps -o args= -p "$(ps -o ppid= -p "$pid" 2>/dev/null | tr -d ' ')" 2>/dev/null | cut -c1-80)"$'\n\n'"$why" \
      "Killing it only stops it until it's started again - also check cron, services and rc.local." \
      "kill process $pid" fix_kill "$pid"
  done < <(ss -Htulpn 2>/dev/null)
}
fix_kill() {
  kill "$1" 2>/dev/null
  sleep 1
  kill -0 "$1" 2>/dev/null && kill -9 "$1" 2>/dev/null
  ! kill -0 "$1" 2>/dev/null
}

check_world_writable() {
  local f
  while IFS= read -r f; do
    [[ -z $f ]] && continue
    add_issue "Permissions" "Anyone can edit $(basename "$f")" \
      "File: $f"$'\n'"$(ls -l "$f")"$'\n\n'"Any user can change this system file." \
      "" "remove write permission for others (chmod o-w)" fix_chmod_ow "$f"
  done < <(find /etc /usr/bin /usr/sbin /usr/local/bin /usr/local/sbin /usr/lib/systemd -xdev -type f -perm -0002 2>/dev/null | head -n 30)
}

# path | max mode | owner | group
FILE_PERMS=(
  "/etc/passwd|644|root|root"
  "/etc/group|644|root|root"
  "/etc/shadow|640|root|shadow"
  "/etc/gshadow|640|root|shadow"
  "/etc/sudoers|440|root|root"
  "/boot/grub/grub.cfg|600|root|root"
)
check_file_perms() {
  local entry path mode owner group cur cur_owner cur_group
  for entry in "${FILE_PERMS[@]}"; do
    IFS='|' read -r path mode owner group <<< "$entry"
    [[ -e $path ]] || continue
    read -r cur cur_owner cur_group < <(stat -c '%a %U %G' "$path")
    getent group "$group" >/dev/null || group=root
    if (( (8#$cur & ~8#$mode) != 0 )) || [[ $cur_owner != "$owner" || $cur_group != "$group" ]]; then
      add_issue "Permissions" "Wrong permissions on $path" \
        "Now      : $cur $cur_owner:$cur_group"$'\n'"Should be: $mode $owner:$group" \
        "" "chmod $mode and chown $owner:$group" fix_perms "$path$SEP$mode$SEP$owner$SEP$group"
    fi
  done
  local entry2 user home
  while IFS= read -r entry2; do
    user=${entry2%%:*}; home=${entry2#*:}
    [[ -d $home ]] || continue
    cur=$(stat -c '%a' "$home")
    if (( (8#$cur & 8#022) != 0 )); then
      add_issue "Permissions" "Others can write in $user's home" \
        "$home is $cur - other users can add or delete files in it." \
        "" "chmod go-w $home" fix_chmod_gow "$home"
    fi
  done < <(user_homes)
}
fix_perms() {
  local path mode owner group
  IFS=$SEP read -r path mode owner group <<< "$1"
  chmod "$mode" "$path" && chown "$owner:$group" "$path"
}
fix_chmod_gow() { chmod go-w "$1"; }

BACKDOOR_CHECKS=(check_listeners check_cron check_systemd_units check_rc_local check_ld_preload
                 check_shell_rc check_hosts check_suid check_world_writable check_file_perms)

# =====================================================================
#  Other menu options
# =====================================================================
policy_audit()   { run_audit "Password & login policy" "${POLICY_CHECKS[@]}"; }
system_audit()   { run_audit "Firewall, updates & kernel" "${SYSTEM_CHECKS[@]}"; }
service_audit()  { run_audit "Services & SSH" "${SERVICE_CHECKS[@]}"; }
backdoor_audit() { run_audit "Backdoors & permissions" "${BACKDOOR_CHECKS[@]}"; }
all_audits() {
  run_audit "All checks" "${POLICY_CHECKS[@]}" "${SERVICE_CHECKS[@]}" "${BACKDOOR_CHECKS[@]}" "${SYSTEM_CHECKS[@]}"
}

view_log() {
  clear
  if [[ -r $LOG_FILE ]]; then
    tail -n 40 "$LOG_FILE"
  else
    info "No log yet ($LOG_FILE)."
  fi
  echo
  pause
}

# =====================================================================
#  Main menu
#  To add a feature: write a function, then add a label + function name here.
# =====================================================================
MENU_LABELS=(
  "Swipe users (keep / remove)"
  "Swipe admins + check sudoers"
  "Swipe installed apps (FTP, games, torrents, hacking tools, snaps...)"
  "Swipe prohibited files (music, video, password lists, personal data)"
  "Check APT repos (old/locked repositories, pins, holds)"
  "Password & login policy"
  "Firewall, updates & kernel settings"
  "Services & SSH"
  "Backdoors & permissions (cron, services, SUID, aliases, listeners)"
  "Run all checks (6-9)"
  "View log"
)
MENU_FUNCS=(
  swipe_users
  swipe_admins
  swipe_apps
  swipe_files
  apt_check
  policy_audit
  system_audit
  service_audit
  backdoor_audit
  all_audits
  view_log
)

main_menu() {
  local choice i
  while true; do
    clear
    echo "${BOLD}  CyberPatriot Hardening Helper${RESET}  ${DIM}(Debian / Mint)${RESET}"
    [[ $DRY_RUN -eq 1 ]] && echo "  ${YELLOW}DRY RUN MODE - no changes will be made${RESET}"
    echo "  ${DIM}Do the forensics questions first. Read the README twice.${RESET}"
    echo
    for i in "${!MENU_LABELS[@]}"; do
      printf "  %2d) %s\n" $((i + 1)) "${MENU_LABELS[i]}"
    done
    echo "   q) Quit"
    echo
    read -rp "  Choose an option: " choice
    case $choice in
      q|Q) clear; exit 0 ;;
      ''|*[!0-9]*) continue ;;
    esac
    if (( choice >= 1 && choice <= ${#MENU_FUNCS[@]} )); then
      "${MENU_FUNCS[choice - 1]}"
    fi
  done
}

main() {
  local arg
  for arg in "$@"; do
    case $arg in
      --dry-run|-n) DRY_RUN=1 ;;
      -h|--help) sed -n '2,/^$/p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    esac
  done
  require_root
  check_os
  log "Script started"
  main_menu
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  main "$@"
fi
