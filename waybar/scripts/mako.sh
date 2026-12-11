#!/bin/sh

active=$(makoctl list -j 2>/dev/null | jq 'length' 2>/dev/null)
history=$(makoctl history -j 2>/dev/null | jq 'length' 2>/dev/null)

active=${active:-0}
history=${history:-0}

# Use active + history if center-show-history=1; otherwise use active only:
total=$((active + history))

alt="notification"
if [ "$(makoctl dnd status)" = "on" ]; then
  alt="dnd"
fi

printf '{"text":"%s","alt":"%s","tooltip":"%s notification(s)","class":"%s"}\n' \
  "$total" "$alt" "$total" "$alt"
