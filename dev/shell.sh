. /w/sim/env.sh
for p in /proc/[0-9]*; do grep -qs quickshell $p/comm && kill -9 ${p#/proc/}; done
nohup qs -c desk > /tmp/qs.log 2>&1 &
sleep 2.5; grep -v INFO /tmp/qs.log
