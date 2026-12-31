import os, time, glob, io, contextlib, traceback
machine.start(); machine.wait_for_unit("multi-user.target")
g = globals()
while not os.path.exists("/w/cmd/stop"):
    for f in sorted(glob.glob("/w/cmd/*.py")):
        src = open(f).read(); os.remove(f)
        b = io.StringIO()
        with contextlib.redirect_stdout(b):
            try: exec(src, g)
            except BaseException: traceback.print_exc(file=b)
        r = f.replace("/cmd/", "/out/")[:-3]
        open(r + ".tmp", "w").write(b.getvalue()); os.rename(r + ".tmp", r + ".txt")
    time.sleep(0.2)
