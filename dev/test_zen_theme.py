"""Tests for bin/zen-theme. Run: python3 -m unittest discover -s dev"""
import configparser
import importlib.machinery
import importlib.util
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

SCRIPT = Path(__file__).resolve().parent.parent / "bin/zen-theme"
sys.dont_write_bytecode = True
loader = importlib.machinery.SourceFileLoader("zen_theme", str(SCRIPT))
zen = importlib.util.module_from_spec(importlib.util.spec_from_loader("zen_theme", loader))
loader.exec_module(zen)

# A gsettings that keeps its keys in a file.
GSETTINGS = """#!/usr/bin/env python3
import json, os, sys
path = os.environ["HOME"] + "/gsettings.json"
db = json.load(open(path)) if os.path.exists(path) else {}
verb, schema, key = sys.argv[1:4]
name = schema + " " + key
start = {"default-profile-uuid": "''", "profile-uuids": "@as []", "palette": "'gnome'", "interface-style": "'dark'",
         "color-scheme": "'default'", "accent-color": "'blue'", "gtk-theme": "'Adwaita'"}
if verb == "get":
    print(db.get(name, start[key]))
else:
    value = sys.argv[4]
    db[name] = value if value[0] in "['@" else "'" + value + "'"
    json.dump(db, open(path, "w"))
"""
ACCENTS = {"aegean": "#1b74c9", "dawn": "#c4506a", "olive": "#3d7d4c", "slate": "#5a6b8c"}
HUES = {"aegean": 242, "dawn": 345, "olive": 150, "slate": 262}


def colours(wall, light):
    h, o = HUES[wall], zen.oklch
    if light:
        c = dict(shell=o(.965, .02, h), pane=o(.995, .002, h), solid=o(.98, .006, h), text=o(.24, .02, h),
                 dim=o(.47, .025, h), accent=ACCENTS[wall], accentText=o(.48, .13, h))
    else:
        c = dict(shell=o(.205, .04, h), pane=o(.205, .025, h), solid=o(.24, .04, h), text=o(.965, .006, h),
                 dim=o(.775, .018, h), accent=ACCENTS[wall], accentText=o(.8, .09, h))
    return dict({k: {"hex": v, "alpha": 1} for k, v in c.items()}, h=h)


class ZenTheme(unittest.TestCase):
    def setUp(self):
        self.home = Path(tempfile.mkdtemp())
        self.addCleanup(shutil.rmtree, self.home)
        bin = self.home / "bin"
        bin.mkdir()
        stubs = {"gsettings": GSETTINGS, "pkill": "#!/bin/sh\necho \"$@\" >> \"$HOME/pkill.log\"\n"}
        stubs.update({app: "#!/bin/sh\n" for app in ("ptyxis", "kitty", "foot", "ghostty")})
        for name, text in stubs.items():
            (bin / name).write_text(text)
            (bin / name).chmod(0o755)
        python = os.path.dirname(shutil.which("python3"))
        self.env = {"HOME": str(self.home), "PATH": f"{bin}:{python}:/bin", "XDG_DATA_DIRS": str(self.home / "share")}
        for theme in ("adw-gtk3", "adw-gtk3-dark"):
            (self.home / "share/themes" / theme / "gtk-3.0").mkdir(parents=True)
        self.look("aegean", False)

    def look(self, wall, light):
        self.put(".local/state/zen/look.json", json.dumps(
            {"wall": wall, "light": light, "colors": {"dark": colours(wall, False), "light": colours(wall, True)}}))

    def put(self, name, text):
        path = self.home / name
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)
        return path

    def text(self, name):
        return (self.home / name).read_text()

    def run_theme(self, *args):
        done = subprocess.run([sys.executable, str(SCRIPT), *args], env=self.env, capture_output=True, text=True)
        self.assertEqual((done.returncode, done.stdout, done.stderr), (0, "", ""))

    def settings(self):
        return json.loads(self.text("gsettings.json"))

    def snapshot(self):
        return {str(p): (p.stat().st_mtime_ns, p.read_bytes()) for p in self.home.rglob("*") if p.is_file()}

    def test_writes_every_app(self):
        self.run_theme()
        for name in ("gtk-4.0/zen.css", "gtk-3.0/zen.css", "qt6ct/qt6ct.conf", "qt6ct/colors/zen.conf",
                     "kitty/zen.conf", "foot/zen.ini", "ghostty/themes/zen"):
            self.assertIn(zen.MARK, self.text(".config/" + name))
        css = self.text(".config/gtk-4.0/zen.css")
        self.assertIn("prefers-color-scheme: dark", css)
        self.assertIn("prefers-color-scheme: light", css)
        self.assertTrue(self.text(".config/gtk-4.0/gtk.css").startswith('@import url("zen.css");'))
        palette = configparser.ConfigParser()
        palette.read_string(self.text(".local/share/org.gnome.Ptyxis/palettes/zen.palette"))
        self.assertEqual(palette.sections(), ["Palette", "Light", "Dark"])
        self.assertEqual(len([k for k in palette["Dark"] if k.startswith("color")]), 16)
        qt = configparser.ConfigParser()
        qt.read_string(self.text(".config/qt6ct/colors/zen.conf"))
        self.assertEqual(len(qt["ColorScheme"]["active_colors"].split(",")), 22)
        got = self.settings()
        self.assertEqual(got["org.gnome.desktop.interface color-scheme"], "'prefer-dark'")
        self.assertEqual(got["org.gnome.desktop.interface gtk-theme"], "'adw-gtk3-dark'")
        self.assertEqual([v for k, v in got.items() if k.endswith(" palette")], ["'zen'"])
        self.assertEqual(got["org.gnome.Ptyxis interface-style"], "'system'")

    def test_second_run_changes_nothing(self):
        self.run_theme()
        before = self.snapshot()
        self.run_theme()
        self.assertEqual(self.snapshot(), before)

    def test_change_of_look(self):
        self.run_theme()
        self.look("dawn", True)
        self.run_theme()
        got = self.settings()
        self.assertEqual(got["org.gnome.desktop.interface color-scheme"], "'prefer-light'")
        self.assertEqual(got["org.gnome.desktop.interface gtk-theme"], "'adw-gtk3'")
        self.assertEqual(got["org.gnome.desktop.interface accent-color"], "'red'")
        self.assertIn("-USR1", self.text("pkill.log"))
        self.assertIn("initial-color-theme=light", self.text(".config/foot/zen.ini"))

    def test_your_files_keep_their_content(self):
        css = self.put(".config/gtk-4.0/gtk.css", "window { color: red; }\n")
        qt = self.put(".config/qt6ct/qt6ct.conf", "[Appearance]\nstyle=Breeze\n")
        kitty = self.put(".config/kitty/zen.conf", "# mine\n")
        self.run_theme()
        self.run_theme()
        self.assertEqual(css.read_text().count("zen.css"), 1)
        self.assertTrue(css.read_text().endswith("window { color: red; }\n"))
        self.assertEqual(qt.read_text(), "[Appearance]\nstyle=Breeze\n")
        self.assertEqual(kitty.read_text(), "# mine\n")

    def test_linked_file_stays_a_link(self):
        real = self.put("dotfiles/foot.ini", "font=monospace:size=11\n")
        link = self.home / ".config/foot/foot.ini"
        link.parent.mkdir(parents=True)
        link.symlink_to(real)
        self.run_theme()
        self.assertTrue(link.is_symlink())
        self.assertIn("include=", real.read_text())

    def test_your_palette_stays_chosen(self):
        self.put("gsettings.json", json.dumps({
            "org.gnome.Ptyxis default-profile-uuid": "'abc'",
            "org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/abc/ palette": "'dracula'"}))
        self.run_theme()
        self.assertEqual(self.settings()["org.gnome.Ptyxis.Profile:/org/gnome/Ptyxis/Profiles/abc/ palette"], "'dracula'")
        self.assertNotIn("org.gnome.Ptyxis interface-style", self.settings())

    def test_remove(self):
        css = self.put(".config/gtk-4.0/gtk.css", "window { color: red; }\n")
        self.run_theme()
        self.run_theme("--remove")
        self.assertEqual(css.read_text(), "window { color: red; }\n")
        for path in (".config/gtk-3.0/gtk.css", ".config/gtk-4.0/zen.css", ".config/qt6ct/qt6ct.conf",
                     ".config/foot/foot.ini", ".config/kitty/kitty.conf"):
            self.assertFalse((self.home / path).exists(), path)
        got = self.settings()
        self.assertEqual(got["org.gnome.desktop.interface color-scheme"], "'default'")
        self.assertEqual(got["org.gnome.desktop.interface gtk-theme"], "'Adwaita'")

    def test_nothing_to_do_without_a_look(self):
        (self.home / ".local/state/zen/look.json").unlink()
        self.run_theme()
        self.assertFalse((self.home / ".config").exists())

    def test_no_gsettings(self):
        (self.home / "bin/gsettings").unlink()
        self.env["PATH"] = str(self.home / "bin")
        self.run_theme()
        self.assertTrue((self.home / ".config/gtk-4.0/zen.css").exists())

    def test_terminal_colours_can_be_read(self):
        for wall in ACCENTS:
            for light in (False, True):
                look = zen.Look(colours(wall, light), light)
                got = look.terminal()
                self.assertEqual(len(got), 16)
                for i in (1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12, 13, 14):
                    self.assertGreaterEqual(zen.contrast(got[i], look.view), 4.5, (wall, light, i))

    def test_accent_names(self):
        self.assertEqual([zen.accent_name(c) for c in ACCENTS.values()], ["blue", "red", "green", "slate"])


if __name__ == "__main__":
    unittest.main()
