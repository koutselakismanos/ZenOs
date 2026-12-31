# Helpers available to every ./vmx snippet.
import shlex, json
def u(cmd, t=40):
    return machine.execute("timeout %d su manos -c %s 2>&1" % (t, shlex.quote("cd; export XDG_RUNTIME_DIR=/run/user/1000 WAYLAND_DISPLAY=wayland-1 DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus XDG_CURRENT_DESKTOP=Hyprland; export HYPRLAND_INSTANCE_SIGNATURE=$(ls -t $XDG_RUNTIME_DIR/hypr 2>/dev/null | head -1); " + cmd)))[1]
def shot(name):
    u("grim /tmp/%s.png" % name); machine.copy_from_machine("/tmp/%s.png" % name)
def ipc(cmd): return u("qs -c desk ipc call desk run %s" % shlex.quote(cmd))
def state(): return json.loads(u("qs -c desk ipc call desk state").strip().splitlines()[-1])
def key(k): machine.send_key(k)                 # "meta_l-spc", "meta_l-2", "esc"
def spawn(cmd): u("setsid %s >/dev/null 2>&1 &" % cmd, 5)
def log(): return u("tail -40 /tmp/qs.log")
def restart_shell(): u("pkill quickshell; pkill -x qs; sleep .5; (setsid qs -c desk >/tmp/qs.log 2>&1 &)", 10); time.sleep(6); return log()
def hold(k, ms): machine.send_monitor_command("sendkey %s %d" % (k, ms))   # returns at once
def move(x, y):
    u("hyprctl dispatch 'hl.dsp.cursor.move({ x = %d, y = %d })'" % (x - 1, y)); machine.send_monitor_command("mouse_move 1 0")
def press(b=1): machine.send_monitor_command("mouse_button %d" % b)          # 1 left, 0 releases
def click(x, y): move(x, y); time.sleep(.3); press(1); time.sleep(.1); press(0); time.sleep(.3)
def fast(on=True):
    # Effects are drawn by the processor here, so switch them off except for a final look.
    v = "false" if on else "true"
    return u("hyprctl eval 'hl.config({ decoration = { dim_inactive = %s, blur = { enabled = %s }, shadow = { enabled = %s } }, animations = { enabled = %s } })'" % (v, v, v, v))
def top(n=4): return "\n".join(l[:80] for l in u("top -bn2 -d1 | grep -E 'Hypr|quicks|foot'").splitlines()[-n:])
def ev(code): return u("hyprctl eval %s" % shlex.quote(code))
