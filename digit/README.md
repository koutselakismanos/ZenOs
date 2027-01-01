# Digit with our additions

[Digit](https://github.com/altugcetin/digit) (MIT) at one fixed version, plus `patches/additions.patch`:
four hot corners, recent files that can be dragged out of the dock, a full-screen workspaces overview with
window pictures, a key on every window while Super is held, new default shortcuts, and Tether (iPhone) in place
of KDE Connect.

- Make the installer: `digit/build.sh > zen-digit.sh`. It is one file that holds the patch.
- Install on Fedora: `bash zen-digit.sh`. Without the additions: `bash zen-digit.sh --original`.
- Link an iPhone: `bash zen-digit.sh --iphone` installs [Tether](https://github.com/zackb/tether) (MIT).
- Move to a newer Digit: change `base` in `install.in`, then make the patch apply to that commit again.
