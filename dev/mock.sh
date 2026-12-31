. /w/sim/env.sh
[ -f /tmp/mock.pid ] && kill $(cat /tmp/mock.pid) 2>/dev/null
nohup python3 /w/sim/hypr.py >/tmp/hypr.log 2>&1 & echo $! > /tmp/mock.pid
