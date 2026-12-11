#!/usr/bin/env bash

declare -gA SAVED_SSID_TO_CONN=()
declare -gA WIFI_SECURITY=()

# Parse an nmcli --terse line into fields, honoring nmcli's backslash escapes.
nmcli_split_terse() {
  local line="$1"
  local -n _fields=$2
  _fields=()
  local field="" i char
  for ((i = 0; i < ${#line}; i++)); do
    char="${line:i:1}"
    if [[ "$char" == "\\" ]]; then
      ((i++))
      if ((i < ${#line})); then
        field+="${line:i:1}"
      else
        field+='\\'
      fi
    elif [[ "$char" == ":" ]]; then
      _fields+=("$field")
      field=""
    else
      field+="$char"
    fi
  done
  _fields+=("$field")
}

# Build a map of saved Wi-Fi SSIDs to connection names.
load_saved_wifi_connections() {
  SAVED_SSID_TO_CONN=()
  local -A active_conns=()
  local line fields name type ssid

  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    nmcli_split_terse "$line" fields
    name="${fields[0]:-}"
    type="${fields[1]:-}"
    [[ "$type" == "802-11-wireless" || "$type" == "wifi" ]] || continue
    active_conns["$name"]=1
  done < <(nmcli -t -f NAME,TYPE connection show --active 2>/dev/null)

  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    nmcli_split_terse "$line" fields
    name="${fields[0]:-}"
    type="${fields[1]:-}"
    [[ "$type" == "802-11-wireless" || "$type" == "wifi" ]] || continue
    ssid=$(nmcli -g 802-11-wireless.ssid connection show "$name" 2>/dev/null)
    [[ -z "$ssid" ]] && ssid="$name"

    if [[ -n "${active_conns[$name]+x}" ]]; then
      SAVED_SSID_TO_CONN["$ssid"]="$name"
    elif [[ -z "${SAVED_SSID_TO_CONN[$ssid]+x}" ]]; then
      SAVED_SSID_TO_CONN["$ssid"]="$name"
    fi
  done < <(nmcli -t -f NAME,TYPE connection show 2>/dev/null)
}

is_saved_ssid() {
  [[ -n "${SAVED_SSID_TO_CONN[$1]+x}" ]]
}

saved_conn_name() {
  printf '%s\n' "${SAVED_SSID_TO_CONN[$1]:-$1}"
}

get_ethernet_interface() {
  nmcli -t -f DEVICE,TYPE device status 2>/dev/null | awk -F: '$2 == "ethernet" { print $1; exit }'
}

build_wifi_menu() {
  wifi_menu_conn=""
  wifi_menu_saved=""
  wifi_menu_unsaved=""
  WIFI_SECURITY=()
  local -A SEEN_SSIDS=()

  nmcli device wifi rescan >/dev/null 2>&1

  load_saved_wifi_connections

  local line fields in_use ssid signal security connected saved idx icons
  local -A best_signal best_line best_state
  local -a order

  while IFS= read -r line; do
    [[ -z "$line" ]] && continue
    nmcli_split_terse "$line" fields
    in_use="${fields[0]:-}"
    ssid="${fields[1]:-}"
    signal="${fields[2]:-0}"
    security="${fields[3]:-}"

    [[ -z "$ssid" ]] && continue
    [[ "$signal" =~ ^[0-9]+$ ]] || signal=0

    WIFI_SECURITY["$ssid"]="$security"

    connected=0
    [[ "$in_use" == "*" ]] && connected=1

    saved=0
    is_saved_ssid "$ssid" && saved=1

    idx=$((signal / 20))
    ((idx > 4)) && idx=4

    if ((connected)); then
      icons=("󰤯" "󰤟" "󰤢" "󰤥" "󰤨")
    elif ((saved)); then
      icons=("󱛏" "󱛋" "󱛌" "󱛍" "󱛎")
    else
      icons=("󰤬" "󰤡" "󰤤" "󰤧" "󰤪")
    fi

    local entry="${icons[$idx]}\t${ssid}"
    local state="unsaved"
    ((saved)) && state="saved"
    ((connected)) && state="connected"

    if [[ -z "${SEEN_SSIDS[$ssid]+x}" ]]; then
      SEEN_SSIDS["$ssid"]=1
      best_signal["$ssid"]=$signal
      best_line["$ssid"]="$entry"
      best_state["$ssid"]="$state"
      order+=("$ssid")
    else
      if [[ "${best_state[$ssid]}" != "connected" ]]; then
        local prev_signal="${best_signal[$ssid]:-0}"
        if ((connected)) || ((signal > prev_signal)); then
          best_signal["$ssid"]=$signal
          best_line["$ssid"]="$entry"
          best_state["$ssid"]="$state"
        fi
      fi
    fi
  done < <(nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY device wifi list 2>/dev/null)

  local s
  for s in "${order[@]}"; do
    case "${best_state[$s]}" in
    connected) wifi_menu_conn+="\t${best_line[$s]}\n" ;;
    saved) wifi_menu_saved+="${best_line[$s]}\n" ;;
    *) wifi_menu_unsaved+="${best_line[$s]}\n" ;;
    esac
  done

  wifi_menu="${wifi_menu_conn}${wifi_menu_saved}${wifi_menu_unsaved}"
}

# --- Main Loop ---
while true; do
  eth_interface=$(get_ethernet_interface)
  eth_state=""
  [[ -n "$eth_interface" ]] && eth_state=$(nmcli -t -f DEVICE,STATE device status 2>/dev/null | awk -F: -v iface="$eth_interface" '$1 == iface { print $2; exit }')
  wifi_status=$(nmcli -g WIFI radio 2>/dev/null)
  [[ -z "$wifi_status" ]] && wifi_status=$(nmcli radio wifi 2>/dev/null)

  build_wifi_menu
  menu_list=""
  if [[ -n "$eth_interface" && "$eth_state" != "unavailable" ]]; then
    if [[ "$eth_state" == "connected" ]]; then
      menu_list+="          Disable Ethernet\n"
    else
      menu_list+="          Enable Ethernet\n"
    fi
  fi
  if [[ "$wifi_status" == "enabled" ]]; then
    menu_list+="            Disable Wi-Fi\n"
  else
    menu_list+="            Enable Wi-Fi\n"
  fi
  menu_list+="${wifi_menu}"
  menu_list=$(printf '%b' "$menu_list" | sed '/^[[:space:]]*$/d')

  chosen=$(printf '%b' "$menu_list" | rofi -theme-str 'configuration { show-icons: false; } window { location: north east; x-offset: -3; y-offset: 0; width: 225px; } listview { columns: 1; lines: 25; } inputbar { enabled: false; } mode-switcher { enabled: false; }' -dmenu -i)
  [[ -z "$chosen" ]] && break

  case "$chosen" in
  *"Disable Ethernet")
    nmcli device disconnect "$eth_interface" >/dev/null 2>&1
    break
    ;;
  *"Enable Ethernet")
    nmcli device connect "$eth_interface" >/dev/null 2>&1
    break
    ;;
  *"Disable Wi-Fi")
    nmcli radio wifi off >/dev/null 2>&1
    break
    ;;
  *"Enable Wi-Fi")
    nmcli radio wifi on >/dev/null 2>&1
    notify-send -e --app-name="Network" "Connection Refreshing" "Listing Networks" -t 5000
    sleep 5
    continue
    ;;
  *)
    if [[ "$chosen" == *""* ]]; then
      ssid=$(printf '%s' "$chosen" | awk -F'\t' '{print $3}')
    else
      ssid=$(printf '%s' "$chosen" | awk -F'\t' '{print $2}')
    fi

    [[ -z "$ssid" ]] && continue

    if is_saved_ssid "$ssid"; then
      conn_name=$(saved_conn_name "$ssid")
      if nmcli connection up id "$conn_name" >/dev/null 2>&1; then
        notify-send -e --app-name="Network" "Connection Established" "Connected to \"$ssid\"."
        break
      fi
      notify-send -e --app-name="Network" "Connection Failed" "Failed to connect to \"$ssid\"."
      break
    fi

    sec="${WIFI_SECURITY[$ssid]:-}"
    if [[ "$sec" != "--" && -n "$sec" ]]; then
      while :; do
        pass=$(rofi -dmenu -theme-str 'window { location: north east; x-offset: -3; y-offset: 0; width: 225px; border: 0; border-radius: 0; } listview { enabled: false; } mode-switcher { enabled: false; } element { enabled: false; }' -dmenu -mesg "Password for $ssid:" -password)
        [[ -z "$pass" ]] && break

        if printf '%s\n' "$pass" | nmcli --ask device wifi connect "$ssid" >/dev/null 2>&1; then
          notify-send -e --app-name="Network" "Connection Established" "Connected to \"$ssid\"."
          exit 0
        fi

        notify-send -e --app-name="Network" "Connection Failed" "Incorrect password for \"$ssid\"."
        nmcli connection delete "$ssid" >/dev/null 2>&1
      done
    else
      if nmcli device wifi connect "$ssid" >/dev/null 2>&1; then
        notify-send -e --app-name="Network" "Connection Established" "Connected to \"$ssid\"."
        exit 0
      fi
      notify-send -e --app-name="Network" "Connection Failed" "Failed to connect to \"$ssid\"."
      nmcli connection delete "$ssid" >/dev/null 2>&1
      exit 0
    fi
    ;;
  esac
done

exit 0
