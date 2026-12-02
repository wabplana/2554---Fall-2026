#!/bin/bash
# =====================================================================
# BIT 2554 -- In-Class Exercise 12-3 setup script
# Shell Scripting: Loops and Branching
#
# Scenario: New River Outfitters, a small outdoor gear shop. The store
# manager wrote short Bash scripts that check stock levels, read the
# inventory file, back up sales reports, and work through order and
# ticket lists. Students run each script with the exact arguments the
# exercise gives them, so every student sees the same output.
#
# The script builds (all in ~/BIT2554/ex12_3, every script 755):
#   stock_level.sh      if / elif / else with numeric tests on $1    (Q1)
#   find_item.sh        grep -q, saves $? and tests it               (Q2)
#   restock.sh          counting while loop                          (Q4)
#   wait_shipment.sh    until [ -f shipment.ready ]                  (Q5)
#   low_stock.sh        while IFS=',' read ... with an if inside     (Q7)
#   tally.sh            while read with a row counter and a total    (Q8)
#   price_tags.sh       for over a typed list (two quoted items)     (Q10)
#   backup_reports.sh   for over reports/*.txt                       (Q11)
#   ticket_check.sh     for over {101..108} with continue and break  (Q13)
#   process_orders.sh   while read with -z continue / STOP break     (Q14)
#   inventory.csv (7 rows), orders.txt (7 lines),
#   reports/ (4 .txt files + 1 .csv file)
#
# No sudo is used. Idempotent: re-running removes and rebuilds the folder.
# Every value below is FIXED. Changing any of them changes the answer key --
# re-verify the key (run each question's commands) after any edit.
# =====================================================================
set -e          # exit immediately on any error
set -o pipefail # catch errors in pipes

# ── FIXED VALUES (update this block each semester) ───────────────────
COMPANY="New River Outfitters"
LOW_LIMIT=5          # low_stock.sh / stock_level.sh: below this is LOW
OVER_LIMIT=20        # stock_level.sh: this many or more is OVERSTOCK
LABELS=4             # restock.sh: number of pick labels
CHECKS=3             # wait_shipment.sh: checks before the shipment is ready
# ─────────────────────────────────────────────────────────────────────

BASE="$HOME/BIT2554/ex12_3"

echo "Setting up Exercise 12-3..."

# ---------------------------------------------------------------------
# 1. Remove anything left from an earlier run of this script
# ---------------------------------------------------------------------
rm -rf "$BASE"
mkdir -p "$BASE"
cd "$BASE"

# ---------------------------------------------------------------------
# 2. Data files
# ---------------------------------------------------------------------
cat > inventory.csv <<'EOF'
Tent,6,4
Sleeping Bag,3,4
Lantern,2,7
Camp Stove,9,7
Water Filter,0,2
Trail Map,15,1
Headlamp,4,7
EOF

cat > orders.txt <<'EOF'
ORD-5501 Tent

ORD-5502 Lantern
ORD-5503 Headlamp

STOP
ORD-5504 Camp Stove
EOF

mkdir -p reports
echo "January sales: 41 units"  > reports/jan_sales.txt
echo "February sales: 37 units" > reports/feb_sales.txt
echo "March sales: 52 units"    > reports/mar_sales.txt
echo "Q1 returns: 6 units"      > reports/returns.txt
printf 'month,units\nJan,41\nFeb,37\nMar,52\n' > reports/q1_summary.csv

# ---------------------------------------------------------------------
# 3. Section 1 -- branching with if / elif / else and exit codes
# ---------------------------------------------------------------------
cat > stock_level.sh <<EOF
#!/bin/bash
# stock_level.sh: rates a stock count given on the command line
qty=\$1
if [ "\$qty" -eq 0 ]
then
  echo "OUT OF STOCK: reorder today"
elif [ "\$qty" -lt $LOW_LIMIT ]
then
  echo "LOW STOCK: \$qty left"
elif [ "\$qty" -ge $OVER_LIMIT ]
then
  echo "OVERSTOCK: put \$qty on sale"
else
  echo "OK: \$qty in stock"
fi
EOF

cat > find_item.sh <<'EOF'
#!/bin/bash
# find_item.sh: checks whether an item is in inventory.csv
grep -q "^$1," inventory.csv
status=$?
if [ "$status" -eq 0 ]
then
  echo "$1 is stocked"
else
  echo "$1 is not stocked (exit $status)"
fi
EOF

# ---------------------------------------------------------------------
# 4. Section 2 -- while and until
# ---------------------------------------------------------------------
cat > restock.sh <<EOF
#!/bin/bash
# restock.sh: prints one pick label for each box in the next restock
count=1
while [ "\$count" -le $LABELS ]
do
  echo "Pick label \$count of $LABELS: aisle \$((count * 3))"
  count=\$((count + 1))
done
echo "Labels done. count is now \$count"
EOF

cat > wait_shipment.sh <<EOF
#!/bin/bash
# wait_shipment.sh: keeps checking until the shipment.ready file appears
checks=0
until [ -f shipment.ready ]
do
  checks=\$((checks + 1))
  echo "Check \$checks: shipment not here yet"
  if [ "\$checks" -eq $CHECKS ]
  then
    touch shipment.ready
  fi
done
echo "Shipment ready after \$checks checks"
EOF

# ---------------------------------------------------------------------
# 5. Section 3 -- reading a file line by line
# ---------------------------------------------------------------------
cat > low_stock.sh <<EOF
#!/bin/bash
# low_stock.sh: lists every item with fewer than $LOW_LIMIT left
while IFS=',' read -r item qty aisle
do
  if [ "\$qty" -lt $LOW_LIMIT ]
  then
    echo "LOW: \$item (\$qty left) in aisle \$aisle"
  fi
done < inventory.csv
EOF

cat > tally.sh <<'EOF'
#!/bin/bash
# tally.sh: counts the rows in inventory.csv and adds up the units
rows=0
total=0
while IFS=',' read -r item qty aisle
do
  rows=$((rows + 1))
  total=$((total + qty))
done < inventory.csv
echo "Rows read: $rows"
echo "Total units in stock: $total"
EOF

# ---------------------------------------------------------------------
# 6. Section 4 -- for loops over a list and over files
# ---------------------------------------------------------------------
cat > price_tags.sh <<'EOF'
#!/bin/bash
# price_tags.sh: prints a price tag for each featured item
tags=0
for item in Tent "Sleeping Bag" Lantern "Camp Stove" Headlamp
do
  tags=$((tags + 1))
  echo "Tag $tags: $item"
done
echo "Tags printed: $tags"
EOF

cat > backup_reports.sh <<'EOF'
#!/bin/bash
# backup_reports.sh: copies every .txt report into the backup folder
mkdir -p backup
count=0
for file in reports/*.txt
do
  cp "$file" backup/
  count=$((count + 1))
  echo "Backed up: $file"
done
echo "Files backed up: $count"
EOF

# ---------------------------------------------------------------------
# 7. Section 5 -- break and continue
# ---------------------------------------------------------------------
cat > ticket_check.sh <<'EOF'
#!/bin/bash
# ticket_check.sh: reviews repair tickets 101 to 108
for ticket in {101..108}
do
  if [ "$ticket" -eq 104 ]
  then
    continue
  fi
  if [ "$ticket" -eq 107 ]
  then
    echo "Ticket $ticket is urgent. Stopping the review."
    break
  fi
  echo "Reviewed ticket $ticket"
done
echo "Review finished"
EOF

cat > process_orders.sh <<'EOF'
#!/bin/bash
# process_orders.sh: works through orders.txt one line at a time
processed=0
while IFS= read -r line
do
  if [ -z "$line" ]
  then
    continue
  fi
  if [ "$line" = "STOP" ]
  then
    echo "STOP found. Ending early."
    break
  fi
  processed=$((processed + 1))
  echo "Processing: $line"
done < orders.txt
echo "Orders processed: $processed"
EOF

# ---------------------------------------------------------------------
# 8. Permissions
# ---------------------------------------------------------------------
chmod 755 ./*.sh
chmod 644 inventory.csv orders.txt reports/*
chmod 755 reports
rm -f shipment.ready

# ---------------------------------------------------------------------
# 9. Check that everything really built before declaring success
# ---------------------------------------------------------------------
ok=1
for s in stock_level.sh find_item.sh restock.sh wait_shipment.sh low_stock.sh \
         tally.sh price_tags.sh backup_reports.sh ticket_check.sh process_orders.sh; do
  [ -x "$s" ] || ok=0
done
[ "$(wc -l < inventory.csv)" -eq 7 ] || ok=0
[ "$(wc -l < orders.txt)" -eq 7 ] || ok=0
[ "$(ls reports | wc -l)" -eq 5 ] || ok=0
if [ "$ok" -ne 1 ]; then
  echo ""
  echo "❌ SETUP FAILED -- the exercise did not build. Re-run the setup command."
  echo "   If it fails again, take a screenshot of this window and contact your instructor."
  exit 1
fi

# ---------------------------------------------------------------------
# 10. Confirmation banner
# ---------------------------------------------------------------------
echo ""
echo "==============================================================="
echo "  ✅ SETUP SUCCESSFUL -- you're ready to begin the exercise!"
echo "  Working directory: ~/BIT2554/ex12_3"
echo "==============================================================="
