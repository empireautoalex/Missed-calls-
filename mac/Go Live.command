#!/bin/bash
# Double-click to set everything up AND go live in one step:
# installs (or updates) the auto-reply, sets your business hours,
# switches off test mode, and shows what it would have done today.
SRC="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/AfterHoursReply"
CONF="$DEST/settings.conf"

echo "== After-hours auto-reply: GO LIVE =="
echo

# 1. Install or update (keeps your settings).
NO_PAUSE=1 /bin/bash "$SRC/Install.command" || { echo "Install failed. See above."; read -n 1 -s -r -p "Press any key to close."; exit 1; }

# 2. Put the business hours and messages from this folder into your settings,
#    and turn test mode off. Your old settings are kept as settings.conf.bak.
if [ "$SRC" != "$DEST" ]; then
  cp "$CONF" "$CONF.bak"
  for key in HOURS_MON HOURS_TUE HOURS_WED HOURS_THU HOURS_FRI HOURS_SAT HOURS_SUN HOURS_TEXT CALL_MESSAGE TEXT_MESSAGE; do
    line="$(grep "^$key=" "$SRC/settings.conf")"
    [ -z "$line" ] && continue
    if grep -q "^$key=" "$CONF"; then
      awk -v k="$key=" -v l="$line" 'index($0, k) == 1 { print l; next } { print }' "$CONF" > "$CONF.new" && mv "$CONF.new" "$CONF"
    else
      echo "$line" >> "$CONF"
    fi
  done
fi
awk 'index($0, "DRY_RUN=") == 1 { print "DRY_RUN=0"; next } { print }' "$CONF" > "$CONF.new" && mv "$CONF.new" "$CONF"
grep -q '^DRY_RUN=' "$CONF" || echo "DRY_RUN=0" >> "$CONF"

# 3. Show the result.
echo
echo "== Your settings =="
grep -E '^(DRY_RUN|HOURS_|AWAY_UNTIL)' "$CONF"
echo
/bin/bash "$DEST/after-hours-reply.sh" --test 2>&1 | tee "$DEST/logs/test-results.txt"
echo
echo "== LIVE. =="
echo "Keep this Mac on, awake and logged in. To check: after closing time, call your"
echo "iPhone from another phone and don't answer. A text should arrive within a minute."
echo "Every reply sent is listed in $DEST/logs/replies.log"
echo
read -n 1 -s -r -p "Press any key to close this window."
echo
