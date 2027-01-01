# Digit with our additions

[Digit](https://github.com/altugcetin/digit) (MIT) at one fixed version, plus `patches/additions.patch`:
four hot corners (workspaces, this app's windows, all apps, show desktop), recent files that can be dragged
out of the dock, and a guide to the keys while Super is held.

- Make the installer: `digit/build.sh > zen-digit.sh`. It is one file that holds the patch.
- Install on Fedora: `bash zen-digit.sh`. Without the additions: `bash zen-digit.sh --original`.
- Move to a newer Digit: change `base` in `install.in`, then make the patch apply to that commit again.
