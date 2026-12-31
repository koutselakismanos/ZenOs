. /w/sim/env.sh
mkdir -p /tmp/run /root/.config /root/Pictures; chmod 700 /tmp/run
ln -sfn /w/dots/config/quickshell /root/.config/quickshell; ln -sfn /w/dots/config/hypr /root/.config/hypr
nohup dbus-daemon --config-file=$(ls /w/pk*/share/dbus-1/session.conf | head -1) --address=$DBUS_SESSION_BUS_ADDRESS --nofork >/tmp/dbus.log 2>&1 &
WLR_BACKENDS=headless WLR_LIBINPUT_NO_DEVICES=1 WLR_RENDERER=pixman nohup sway --unsupported-gpu -c /w/sim/sway.conf >/tmp/sway.log 2>&1 &
nohup python3 /w/sim/hypr.py >/tmp/hypr.log 2>&1 &
sleep 2; ls /tmp/run; for f in sway dbus hypr; do echo "== $f"; tail -n 4 /tmp/$f.log; done
