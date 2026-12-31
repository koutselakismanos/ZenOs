# Checking the desktop without a Fedora computer

Two ways, both used from a Linux container with Nix. The scripts expect this repo at /w/dots and themselves at /w/sim and /w/vm.

- Fast: `up.sh` starts sway without a screen, `hypr.py` answers in place of Hyprland, `shell.sh` runs the shell, `mouse.py` is the mouse. `sx` runs commands and takes screenshots in under a second.
- Real Hyprland: `vm/test.nix` builds a virtual machine, `vm/loop.py` runs it, `vmx` sends it Python snippets (see `vm/lib.py`). Slow without a graphics card, so use it for a last check.
