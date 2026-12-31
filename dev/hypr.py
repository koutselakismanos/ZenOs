"""A stand-in for Hyprland's two sockets, so the shell can run under any wlroots compositor. For fast checks only."""
import json, os, re, socket, threading, time
D = os.environ["XDG_RUNTIME_DIR"] + "/hypr/" + os.environ["HYPRLAND_INSTANCE_SIGNATURE"]
os.makedirs(D, exist_ok=True)
S = {"ws": 1, "special": 0, "active": "a1"}
def win(a, cls, title, ws, x, y, w, h): return dict(address="0x" + a, mapped=True, hidden=False, at=[x, y], size=[w, h], workspace=ws, floating=False, monitor=0, **{"class": cls}, title=title)
W = [win("a1", "foot", "login.ts", 1, 52, 12, 764, 876), win("a2", "org.gnome.Nautilus", "Documents", 1, 828, 12, 600, 432), win("a3", "foot", "npm test", 1, 828, 456, 600, 432),
     win("b1", "org.gnome.Calculator", "Calculator", 2, 52, 12, 682, 876), win("b2", "foot", "ferry times", 2, 746, 12, 682, 876), win("c1", "foot", "Invoice", 3, 52, 12, 1376, 876)]
subs = []; log = open("/tmp/sim-dispatch.log", "a", buffering=1)
name = lambda n: "special:pad" if n < 0 else str(n)
wsj = lambda n: {"id": n, "name": name(n), "address": str(n)}
def emit(*lines):
    for c in subs[:]:
        try: c.sendall("".join(l + "\n" for l in lines).encode())
        except OSError: subs.remove(c)
def answer(q):
    q = q.split("/", 1)[-1] if q[:3] in ("j/m", "j/w", "j/c", "j/s") else q
    if q == "status": return json.dumps({"configProvider": "lua"})
    if q == "monitors": return json.dumps([dict(id=0, name="HEADLESS-1", description="sim", x=0, y=0, width=1440, height=900, scale=1.0, focused=True, activeWorkspace=wsj(S["ws"]), specialWorkspace={"id": S["special"], "name": name(S["special"]) if S["special"] else ""})])
    if q == "workspaces": return json.dumps([dict(wsj(n), monitor="HEADLESS-1", monitorID=0, windows=1, hasfullscreen=False) for n in sorted({w["workspace"] for w in W} | {S["ws"]})])
    if q == "clients": return json.dumps([dict(w, workspace=wsj(w["workspace"])) for w in W])
    if q.startswith("dispatch "):
        log.write(q + "\n"); d = q[9:]; a = re.search(r"address:0x(\w+)", d); t = next((w for w in W if a and w["address"] == "0x" + a[1]), None); n = re.search(r"workspace = (\d+)", d)
        def go(k):
            if k not in {w["workspace"] for w in W}: emit("createworkspacev2>>%d,%s" % (k, name(k)))
            S["ws"] = k; emit("workspacev2>>%d,%s" % (k, name(k)))
        if "focus" in d and n: go(int(n[1]))
        elif "focus" in d and t: go(t["workspace"]) if t["workspace"] != S["ws"] else None; S["active"] = t["address"][2:]; emit("focusedmon>>HEADLESS-1,%s" % S["ws"], "activewindowv2>>" + S["active"])
        elif "window.move" in d and t and n: t["workspace"] = int(n[1]); emit("createworkspacev2>>%s,%s" % (n[1], n[1]), "movewindowv2>>%s,%s,%s" % (t["address"][2:], n[1], n[1]))
        elif "close" in d and t: W.remove(t); emit("closewindow>>" + t["address"][2:])
        elif "toggle_special" in d: S["special"] = 0 if S["special"] else -98; emit("activespecialv2>>%s,%s,HEADLESS-1" % (("-98", "special:pad") if S["special"] else ("", "")))
        return "ok"
    if q.startswith("emit "): emit(q[5:]); return "ok"
    return "unknown request"
def serve(p, f):
    p = D + "/" + p
    if os.path.exists(p): os.remove(p)
    s = socket.socket(socket.AF_UNIX); s.bind(p); s.listen(16)
    while True: threading.Thread(target=f, args=(s.accept()[0],), daemon=True).start()
def req(c):
    q = c.recv(65536).decode(); c.sendall(answer(q).encode()); c.close()
def sub(c): subs.append(c); time.sleep(.3); emit("focusedmon>>HEADLESS-1,%s" % S["ws"], "activewindowv2>>" + S["active"])
threading.Thread(target=serve, args=(".socket2.sock", sub), daemon=True).start()
serve(".socket.sock", req)
