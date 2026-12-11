#!/usr/bin/env bash

declare -A DNS_PROVIDERS=(
  ["LibreDNS (no ads)"]="noads.libredns.gr"
  ["Mullvad (adblock)"]="adblock.dns.mullvad.net"
  ["AdGuard (adblock)"]="dns.adguard-dns.com"
  ["Cloudflare 1.1.1.1"]="one.one.one.one"
  ["NextDNS 638d8e"]="638d8e.dns.nextdns.io"
  ["OpenBLD"]="dns.openbld.net"
  ["BlahDNS DE (DoT)"]="dot-de.blahdns.com"
  ["Automatic (DHCP)"]="__auto__"
)

PROVIDER_ORDER=("LibreDNS (no ads)" "Mullvad (adblock)" "AdGuard (adblock)" "Cloudflare 1.1.1.1" "NextDNS 638d8e" "OpenBLD" "BlahDNS DE (DoT)" "Automatic (DHCP)")

STATE="${XDG_CACHE_HOME:-$HOME/.cache}/rofi-dns.current"

# Active connection, overridable with DNS_CONN
CONN="${DNS_CONN:-$(nmcli -t -f NAME connection show --active | head -n1)}"
[ -z "$CONN" ] && {
  notify-send \
    -e \
    -a DNS -u low -t 1500 \
    -h string:x-canonical-private-synchronous:DNS \
    "DNS" "No active connection"; exit 1
}

# Currently configured IPv4 DNS servers
cur_ips=$(nmcli -g ipv4.dns connection show "$CONN" | tr ',' ' ' | xargs)

# Last provider applied with this script (no DNS lookups needed)
current_provider=""
[ -f "$STATE" ] && current_provider=$(<"$STATE")

# Build provider menu list, marking the current one
providers_list=""
for provider in "${PROVIDER_ORDER[@]}"; do
  value="${DNS_PROVIDERS[$provider]}"
  marker="  "
  if [ "$value" = "__auto__" ]; then
    [ -z "$cur_ips" ] && marker=$'\t'
  elif [ -n "$cur_ips" ] && [ "$provider" = "$current_provider" ]; then
    marker=$'\t'
  fi
  providers_list+="${marker}${provider}\n"
done
# Remove trailing newline
providers_list=$(echo -e "$providers_list" | sed '/^$/d')

# Select DNS provider
selected_option=$(
  echo -e "$providers_list" | rofi -dmenu -i -mesg "DNS: $CONN: ${cur_ips:-auto}" -theme-str 'configuration { show-icons: false; } window { location: north east; x-offset: -3; y-offset: 0; width: 225px; } listview { columns: 1; lines: 25; } inputbar { enabled: false; } mode-switcher { enabled: false; }'
)
[ -z "$selected_option" ] && exit

# Strip the current-DNS indicator
selected_option="${selected_option#$'\t'}"
selected_option="${selected_option#  }"

# If selection is not a valid provider, exit
value="${DNS_PROVIDERS[$selected_option]:-}"
[ -z "$value" ] && exit

if [ "$value" = "__auto__" ]; then
  nmcli connection modify "$CONN" ipv4.ignore-auto-dns no ipv4.dns ""
  nmcli connection modify "$CONN" ipv6.ignore-auto-dns no ipv6.dns ""
else
  # Bound the lookup: a broken DNS can otherwise hang here
  ips=$(timeout 10 getent ahostsv4 "$value" | awk '{print $1}' | sort -u)
  [ -z "$ips" ] && {
    notify-send \
      -e \
      -a DNS -u low -t 1500 \
      -h string:x-canonical-private-synchronous:DNS \
      "DNS" "Could not resolve <b>$value</b>"; exit 1
  }
  nmcli connection modify "$CONN" ipv4.dns "$ips" ipv4.ignore-auto-dns yes
fi

nmcli connection up "$CONN" >/dev/null
printf '%s\n' "$selected_option" >"$STATE"
message="<b>$selected_option</b> applied to <b>$CONN</b>"
notify-send \
  -e \
  -a DNS -u low -t 1500 \
  -h string:x-canonical-private-synchronous:DNS \
  "DNS" "$message"
