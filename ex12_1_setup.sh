#!/bin/bash
# =====================================================================
# BIT 2554 -- In-Class Exercise 12-1 setup script
# Shell Scripting: Reading Input
#
# Scenario: Copper Kettle Catering, a small catering company. The office
# manager wrote short Bash scripts to take orders, sign staff in, and read
# order data. Students run each script with the exact input the exercise
# gives them, so every student sees the same output.
#
# The script builds (all in ~/BIT2554/ex12_1, every script 755):
#   new_order.sh       read with no prompt                       (Q1)
#   event_info.sh      read -p with 3 variables (extras go last) (Q2)
#   staff_login.sh     read -s                                   (Q4)
#   confirm_order.sh   read -n 1                                 (Q5)
#   quick_quote.sh     read -t 5, prints read's exit code        (Q7)
#   path_check.sh      read without -r, then with -r             (Q8)
#   next_event.sh      IFS=',' read < events.csv                 (Q10)
#   vendor.sh          IFS='|' read < vendors.txt                (Q11)
#   order_summary.sh   $0 $1 $2 $3 $# "$@"                       (Q13, Q14)
#   events.csv (2 lines), vendors.txt (2 lines)
#
# No sudo is used. Idempotent: re-running removes and rebuilds the folder.
# Every value below is FIXED. Changing any of them changes the answer key --
# re-verify the key (run each question's commands) after any edit.
# =====================================================================
set -e          # exit immediately on any error
set -o pipefail # catch errors in pipes

# ── FIXED VALUES (update this block each semester) ───────────────────
COMPANY="Copper Kettle Catering"
ORDER_NUM=7310
STATION=4
TIMEOUT=5
# ─────────────────────────────────────────────────────────────────────

BASE="$HOME/BIT2554/ex12_1"

echo "Setting up Exercise 12-1..."

# ---------------------------------------------------------------------
# 1. Remove anything left from an earlier run of this script
# ---------------------------------------------------------------------
rm -rf "$BASE"
mkdir -p "$BASE"
cd "$BASE"

# ---------------------------------------------------------------------
# 2. Section 1 -- read with no prompt, then read -p with 3 variables
# ---------------------------------------------------------------------
cat > new_order.sh <<EOF
#!/bin/bash
# new_order.sh: starts a new order for $COMPANY
read -r client
echo "New order started for \$client"
echo "Order number: $ORDER_NUM"
EOF

cat > event_info.sh <<'EOF'
#!/bin/bash
# event_info.sh: collects the basic event details
read -r -p "Client, event, venue: " client event venue
echo "Client: $client"
echo "Event: $event"
echo "Venue: $venue"
EOF

# ---------------------------------------------------------------------
# 3. Section 2 -- read -s and read -n 1
# ---------------------------------------------------------------------
cat > staff_login.sh <<EOF
#!/bin/bash
# staff_login.sh: kitchen tablet sign-in
read -r -s -p "Staff PIN: " pin
echo
echo "PIN received. Kitchen station $STATION is unlocked."
EOF

cat > confirm_order.sh <<EOF
#!/bin/bash
# confirm_order.sh: one-key confirmation before an order goes to the kitchen
read -r -n 1 -p "Confirm order $ORDER_NUM? (y/n) " answer
echo
echo "You pressed: \$answer"
EOF

# ---------------------------------------------------------------------
# 4. Section 3 -- read -t (timeout) and read with/without -r
# ---------------------------------------------------------------------
cat > quick_quote.sh <<EOF
#!/bin/bash
# quick_quote.sh: price check that gives up if nobody answers
read -r -t $TIMEOUT -p "Menu code ($TIMEOUT seconds): " code
result=\$?
echo
echo "read exit code: \$result"
echo "Menu code entered: \$code"
EOF

cat > path_check.sh <<'EOF'
#!/bin/bash
# path_check.sh: saves the location of a client's menu file
read -p "Menu file path (no -r): " path1
read -r -p "Menu file path (with -r): " path2
echo "Saved without -r: $path1"
echo "Saved with -r:    $path2"
EOF

# ---------------------------------------------------------------------
# 5. Section 4 -- reading from files with IFS
# ---------------------------------------------------------------------
cat > events.csv <<'EOF'
Dana Reyes,Wedding,120,Mill Mountain Park
Marcus Lee,Retirement Party,45,Hotel Roanoke
EOF

cat > next_event.sh <<'EOF'
#!/bin/bash
# next_event.sh: shows the next event on the calendar
IFS=',' read -r client event guests venue < events.csv
echo "Client: $client"
echo "Event: $event"
echo "Guests: $guests"
echo "Venue: $venue"
EOF

cat > vendors.txt <<'EOF'
Valley Produce|produce|Tuesday|540-555-0142
Blue Ridge Bakery|bread|Friday|540-555-0178
EOF

cat > vendor.sh <<'EOF'
#!/bin/bash
# vendor.sh: shows the first supplier on the vendor list
IFS='|' read -r vendor category rest < vendors.txt
echo "Vendor: $vendor"
echo "Category: $category"
echo "Rest of line: $rest"
EOF

# ---------------------------------------------------------------------
# 6. Section 5 -- command-line arguments
# ---------------------------------------------------------------------
cat > order_summary.sh <<'EOF'
#!/bin/bash
# order_summary.sh: one-line order summary from command-line arguments
echo "Script name: $0"
echo "Client: $1"
echo "Event: $2"
echo "Guests: $3"
echo "Argument count: $#"
echo "All arguments: $@"
EOF

# ---------------------------------------------------------------------
# 7. Permissions
# ---------------------------------------------------------------------
chmod 755 ./*.sh
chmod 644 events.csv vendors.txt

# ---------------------------------------------------------------------
# 8. Check that everything really built before declaring success
# ---------------------------------------------------------------------
ok=1
for s in new_order.sh event_info.sh staff_login.sh confirm_order.sh quick_quote.sh \
         path_check.sh next_event.sh vendor.sh order_summary.sh; do
  [ -x "$s" ] || ok=0
done
[ "$(wc -l < events.csv)" -eq 2 ] || ok=0
[ "$(wc -l < vendors.txt)" -eq 2 ] || ok=0
if [ "$ok" -ne 1 ]; then
  echo ""
  echo "❌ SETUP FAILED -- the exercise did not build. Re-run the setup command."
  echo "   If it fails again, take a screenshot of this window and contact your instructor."
  exit 1
fi

# ---------------------------------------------------------------------
# 9. Confirmation banner
# ---------------------------------------------------------------------
echo ""
echo "==============================================================="
echo "  ✅ SETUP SUCCESSFUL -- you're ready to begin the exercise!"
echo "  Working directory: ~/BIT2554/ex12_1"
echo "==============================================================="
