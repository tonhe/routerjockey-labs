#!/bin/bash
# Shut all three links on both switches, bring them back, and show who bundled.
#
#   ./flap.sh "3 2 1"   one link at a time, in that order
#   ./flap.sh all       all three at the same instant on both switches
set -eu
ORDER=${1:?usage: flap.sh \"3 2 1\" or flap.sh all}

conf() { docker exec "clab-lacp3-$1" Cli -p 15 -c $'configure\ninterface '"$2"$'\n'"$3" >/dev/null; }
both() { conf sw1 "$1" "$2" & conf sw2 "$1" "$2" & wait; }

both Ethernet1-3 shutdown
sleep 4
if [ "$ORDER" = all ]; then
  both Ethernet1-3 "no shutdown"
else
  for i in $ORDER; do both "Ethernet$i" "no shutdown"; sleep 5; done
fi
sleep 15
for n in sw1 sw2; do
  echo "--- $n"
  docker exec "clab-lacp3-$n" Cli -p 15 -c "show lacp internal all-ports brief" | tr -d '\r' | grep -E '^Et'
done
