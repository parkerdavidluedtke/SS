#!/bin/bash
# mac-firewall-audit-bind.sh — Enable macOS firewall and write an audit log
# tied to the invoking user (UID) and this Mac's Hardware UUID.
#
# The Application Firewall is system-wide (not per-UID). This script records
# who ran the change and your machine identity in a log you own.
#
# Usage (from your account — do NOT use "sudo su"):
#   chmod +x mac-firewall-audit-bind.sh
#   sudo ./mac-firewall-audit-bind.sh
#   sudo ./mac-firewall-audit-bind.sh ~/Desktop/my-pasted-audit.txt
#   pbpaste | sudo ./mac-firewall-audit-bind.sh -
#
# Log directory:
#   ~/Library/Logs/SS-security/

set -euo pipefail

if [[ "${EUID:-$(id -u)}" -ne 0 ]]; then
  echo "Run with sudo from your user account (not sudo su):" >&2
  echo "  sudo $0 [optional-paste-file-or -]" >&2
  exit 1
fi

REAL_USER="${SUDO_USER:-}"
if [[ -z "$REAL_USER" || "$REAL_USER" == "root" ]]; then
  echo "SUDO_USER is empty. Exit root shell (exit) and run:" >&2
  echo "  sudo $0" >&2
  echo "Do not run from 'sudo su' — the log cannot be bound to your account." >&2
  exit 1
fi

REAL_HOME=$(dscl . -read "/Users/$REAL_USER" NFSHomeDirectory 2>/dev/null | awk '{print $2}')
if [[ -z "$REAL_HOME" || ! -d "$REAL_HOME" ]]; then
  REAL_HOME="/Users/$REAL_USER"
fi

REAL_UID=$(id -u "$REAL_USER" 2>/dev/null || dscl . -read "/Users/$REAL_USER" UniqueID 2>/dev/null | awk '{print $2}')
HW_UUID=$(system_profiler SPHardwareDataType 2>/dev/null | awk -F': ' '/Hardware UUID/ {print $2; exit}')
SERIAL=$(system_profiler SPHardwareDataType 2>/dev/null | awk -F': ' '/Serial Number/ {print $2; exit}')
HOSTNAME=$(hostname)
MACOS_VER=$(sw_vers -productVersion 2>/dev/null || echo "unknown")
MACOS_BUILD=$(sw_vers -buildVersion 2>/dev/null || echo "unknown")

LOG_DIR="$REAL_HOME/Library/Logs/SS-security"
mkdir -p "$LOG_DIR"
TS=$(date -u +"%Y-%m-%dT%H:%M:%SZ")
LOG_FILE="${LOG_DIR}/firewall-bind-$(date +%Y%m%d-%H%M%S).log"

fw_state() {
  /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate 2>/dev/null || echo "unknown"
}

fw_stealth() {
  /usr/libexec/ApplicationFirewall/socketfilterfw --getstealthmode 2>/dev/null || echo "unknown"
}

{
  echo "=== SS firewall bind audit ==="
  echo "timestamp_utc: $TS"
  echo "action: enable_application_firewall"
  echo "bound_user: $REAL_USER"
  echo "bound_uid: $REAL_UID"
  echo "hardware_uuid: ${HW_UUID:-unknown}"
  echo "serial_number: ${SERIAL:-unknown}"
  echo "hostname: $HOSTNAME"
  echo "macos: $MACOS_VER ($MACOS_BUILD)"
  echo "executed_by_euid: $(id -u)"
  echo "executed_by_user: $(whoami)"
  echo ""
  echo "--- firewall before ---"
  fw_state
  fw_stealth
  echo ""
} >"$LOG_FILE"

PASTE_ARG="${1:-}"
if [[ -n "$PASTE_ARG" ]]; then
  {
    echo "--- pasted / supplied audit material ---"
    if [[ "$PASTE_ARG" == "-" ]]; then
      cat
    elif [[ -f "$PASTE_ARG" ]]; then
      cat "$PASTE_ARG"
    else
      echo "(no file at: $PASTE_ARG)"
    fi
    echo ""
  } >>"$LOG_FILE"
fi

/usr/libexec/ApplicationFirewall/socketfilterfw --setglobalstate on >/dev/null 2>&1 || true
/usr/libexec/ApplicationFirewall/socketfilterfw --setstealthmode on >/dev/null 2>&1 || true

{
  echo "--- firewall after ---"
  fw_state
  fw_stealth
  echo ""
  echo "note: macOS firewall is system-wide; bound_user/bound_uid/hardware_uuid"
  echo "      document who authorized this change on this machine."
  echo "=== end ==="
} >>"$LOG_FILE"

chown "$REAL_USER" "$LOG_FILE"
chmod 600 "$LOG_FILE"
chown "$REAL_USER" "$LOG_DIR"

echo "Firewall enabled (system-wide)."
echo "Audit log (owned by $REAL_USER, UID $REAL_UID):"
echo "  $LOG_FILE"
echo "Hardware UUID recorded: ${HW_UUID:-unknown}"
