export HOME=/root XDG_RUNTIME_DIR=/tmp/run WAYLAND_DISPLAY=wayland-1 HYPRLAND_INSTANCE_SIGNATURE=sim XDG_CURRENT_DESKTOP=Hyprland DBUS_SESSION_BUS_ADDRESS=unix:path=/tmp/run/bus
export LC_ALL=C.UTF-8
export PATH=/w/sway/bin:/w/qsbin/bin:$(ls -d /w/pk*/bin | tr '\n' ':')$PATH
export XDG_DATA_DIRS=$(ls -d /w/pk*/share | tr '\n' ':')
export SWAYSOCK=/tmp/run/sway.sock FONTCONFIG_FILE=/w/sim/fonts.conf LIBGL_ALWAYS_SOFTWARE=1 QT_QUICK_BACKEND=${BACK-software}
export QT_QUICK_BACKEND= __EGL_VENDOR_LIBRARY_FILENAMES=/w/mesa/share/glvnd/egl_vendor.d/50_mesa.json LIBGL_DRIVERS_PATH=/w/mesa/lib/dri
run() { qs -c desk ipc call desk run "$1" 2>/dev/null; }
state() { qs -c desk ipc call desk state 2>/dev/null; }
shot() { grim /w/out/$1.png; }
mv() { echo "m $1 $2" > /tmp/mouse; sleep .03; }
press() { echo d > /tmp/mouse; sleep .05; }
release() { echo u > /tmp/mouse; sleep .05; }
click() { mv $1 $2; sleep .1; press; release; }
