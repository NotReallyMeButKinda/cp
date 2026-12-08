#!/usr/bin/env bash
# cp-harden.sh - CyberPatriot hardening helper for Debian / Linux Mint
#
# Practice tool for training images. Check the current CyberPatriot rules before
# using any pre-written script in a scored round.
#
# Usage:
#   sudo ./cp-harden.sh            # normal mode
#   ./cp-harden.sh --dry-run       # practice mode: nothing is changed
#
# Swipe controls:
#   <- / a / h   remove / disable (swipe left)
#   -> / d / l   keep             (swipe right)
#   u            undo the last swipe
#   q            stop and go to review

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
declare -A BACKED_UP=()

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
# --- Games ---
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
logkeys|Hacking tool|Keylogger
macchanger|Hacking tool|MAC address spoofer
yersinia|Hacking tool|Network attack tool
EOF
)

# ---------- colors ----------
if [[ -t 1 ]]; then
  RED=$'\e[31m'; GREEN=$'\e[32m'; YELLOW=$'\e[33m'; BLUE=$'\e[34m'
  BOLD=$'\e[1m'; DIM=$'\e[2m'; RESET=$'\e[0m'
else
  RED=""; GREEN=""; YELLOW=""; BLUE=""; BOLD=""; DIM=""; RESET=""
fi

# ---------- helpers ----------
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

restore_terminal() { tput cnorm 2>/dev/null; stty sane 2>/dev/null; }
trap restore_terminal EXIT
trap 'restore_terminal; echo; exit 130' INT

require_root() {
  if [[ $EUID -ne 0 && $DRY_RUN -eq 0 ]]; then
    err "This script must be run as root:  sudo $0"
    err "Or try it safely with:            $0 --dry-run"
    exit 1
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
  echo "$BACKUP_SESSION"
}

# Copy a file into the session backup folder (keeping its full path), once.
backup_file() {
  local f=$1 dir
  [[ $DRY_RUN -eq 1 || -n ${BACKED_UP[$f]:-} || ! -e $f ]] && return 0
  backup_session_dir >/dev/null
  dir=$BACKUP_SESSION
  cp -a --parents "$f" "$dir"/ && BACKED_UP[$f]=1
  log "Backed up $f to $dir$f"
}

backup_account_files() {
  local f
  for f in /etc/passwd /etc/shadow /etc/group /etc/gshadow; do backup_file "$f"; done
  [[ $DRY_RUN -eq 0 ]] && ok "Backed up account files to $BACKUP_SESSION"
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

# =====================================================================
#  2) Swipe installed apps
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

draw_app_card() {
  local pkg=$1 index=$2 total=$3 category note summary version units u state enabled color
  category=${APP_CATEGORY[$pkg]}
  note=${APP_NOTE[$pkg]}
  summary=$(dpkg-query -W -f='${binary:Summary}' "$pkg" 2>/dev/null)
  version=$(dpkg-query -W -f='${Version}' "$pkg" 2>/dev/null)
  case $category in
    "Hacking tool") color=$RED ;;
    *)              color=$YELLOW ;;
  esac

  card_header "App Swipe" "$index" "$total" "$pkg"
  echo "  Category    : ${color}${category}${RESET}"
  echo "  What it is  : ${summary:-unknown}"
  echo "  Version     : ${version:-unknown}"
  echo "  Why flagged : $note"

  units=$(dpkg -L "$pkg" 2>/dev/null | grep -E '/systemd/system/[^/@]+\.(service|socket)$' | xargs -r -n1 basename | sort -u)
  for u in $units; do
    state=$(systemctl is-active "$u" 2>/dev/null)
    enabled=$(systemctl is-enabled "$u" 2>/dev/null)
    if [[ $state == active ]]; then
      echo "  Service     : $u ${RED}(RUNNING, ${enabled:-?})${RESET}"
    else
      echo "  Service     : $u (${state:-?}, ${enabled:-?})"
    fi
  done

  if needs_readme_check "$category"; then
    echo
    echo "  ${YELLOW}! Check the README - if this is a required service, KEEP it${RESET}"
    echo "  ${YELLOW}  (and secure it instead).${RESET}"
  fi
  card_footer
}

swipe_apps() {
  local -a apps=() decisions=() to_remove=() sim_removed=() extras=()
  local pkg installed sim_out p
  SWIPE_LEFT="REMOVE"; SWIPE_RIGHT="KEEP"

  load_app_list
  info "Checking installed packages..."
  installed=$(dpkg-query -W -f='${Package}\t${db:Status-Abbrev}\n' "${APP_ORDER[@]}" 2>/dev/null \
              | awk -F'\t' '$2 ~ /^ii/ {print $1}')
  for pkg in "${APP_ORDER[@]}"; do
    grep -qxF "$pkg" <<< "$installed" && apps+=("$pkg")
  done

  if [[ ${#apps[@]} -eq 0 ]]; then
    ok "None of the ${#APP_ORDER[@]} listed apps are installed."
    info "Still worth checking manually: flatpak list, snap list, and files in /home, /opt, /usr/local/bin"
    pause; return
  fi

  swipe_engine apps decisions draw_app_card label_plain
  review_decisions apps decisions to_remove label_plain

  if [[ ${#to_remove[@]} -eq 0 ]]; then
    info "Nothing marked for removal."; pause; return
  fi

  # Simulate first so we can show anything ELSE apt would remove.
  info "Simulating removal..."
  if ! sim_out=$(LC_ALL=C apt-get -s purge "${to_remove[@]}" 2>&1); then
    err "apt could not plan the removal:"
    echo "$sim_out" | tail -n 15
    pause; return
  fi
  mapfile -t sim_removed < <(awk '$1=="Purg" || $1=="Remv" {print $2}' <<< "$sim_out")
  for p in "${sim_removed[@]}"; do
    printf '%s\n' "${to_remove[@]}" | grep -qxF "$p" || extras+=("$p")
  done
  if [[ ${#extras[@]} -gt 0 ]]; then
    echo
    warn "apt will ALSO remove these because they depend on what you picked:"
    printf "    ${YELLOW}%s${RESET}\n" "${extras[@]}"
    warn "If any of those are needed (check the README), answer no."
  fi
  echo

  if ! confirm_yes "Purge ${#sim_removed[@]} package(s)?"; then
    info "Cancelled. Nothing was removed."; pause; return
  fi

  if [[ $DRY_RUN -eq 1 ]]; then
    ok "[dry-run] would run: apt-get purge -y ${to_remove[*]}"
    log "Would purge packages: ${to_remove[*]} (plus: ${extras[*]:-none})"
    pause; return
  fi

  if DEBIAN_FRONTEND=noninteractive apt-get purge -y "${to_remove[@]}"; then
    ok "Removed: ${to_remove[*]}"
    log "Purged packages: ${to_remove[*]} (plus: ${extras[*]:-none})"
  else
    err "apt-get purge failed (see output above)."
    log "FAILED to purge packages: ${to_remove[*]}"
  fi
  echo
  pause
}

# =====================================================================
#  3) APT repository / pinning check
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
  local kind file lines reason n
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
      backup_file "$file"
      rm -f -- "$file" && ok "Moved $file to $BACKUP_SESSION$file" ;;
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
#  Other menu options
# =====================================================================
coming_soon() {
  info "This feature hasn't been written yet."
  pause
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
  "Swipe installed apps (FTP, games, torrents, hacking tools...)"
  "Check APT repos (old/locked repositories, pins, holds)"
  "Swipe admins (sudo group)        ${DIM}[coming soon]${RESET}"
  "Password & lockout policy        ${DIM}[coming soon]${RESET}"
  "Firewall (ufw)                   ${DIM}[coming soon]${RESET}"
  "Updates                          ${DIM}[coming soon]${RESET}"
  "SSH hardening                    ${DIM}[coming soon]${RESET}"
  "View log"
)
MENU_FUNCS=(
  swipe_users
  swipe_apps
  apt_check
  coming_soon
  coming_soon
  coming_soon
  coming_soon
  coming_soon
  view_log
)

main_menu() {
  local choice i
  while true; do
    clear
    echo "${BOLD}  CyberPatriot Hardening Helper${RESET}  ${DIM}(Debian / Mint)${RESET}"
    [[ $DRY_RUN -eq 1 ]] && echo "  ${YELLOW}DRY RUN MODE - no changes will be made${RESET}"
    echo
    for i in "${!MENU_LABELS[@]}"; do
      printf "  %d) %s\n" $((i + 1)) "${MENU_LABELS[i]}"
    done
    echo "  q) Quit"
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
