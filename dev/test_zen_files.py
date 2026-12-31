"""Run as an ordinary user, with gio installed: python3 dev/test_zen_files.py"""
import json
import os
import shutil
import subprocess
import sys
import tempfile
import unittest

TOOL = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "bin", "zen-files")


class Files(unittest.TestCase):
    def setUp(self):
        # Inside the real home, so gio uses the home trash and not one on another disk.
        self.home = tempfile.mkdtemp(prefix=".zen-test-", dir=os.path.expanduser("~"))
        self.addCleanup(shutil.rmtree, self.home, True)
        self.env = {k: v for k, v in os.environ.items() if not k.startswith("XDG_")}
        self.env.update(HOME=self.home, XDG_DATA_HOME=self.path(".local/share"), LC_ALL="C.UTF-8")
        self.trash = self.path(".local/share/Trash")

    def path(self, *parts):
        return os.path.join(self.home, *parts)

    def make(self, path, text="x"):
        full = self.path(path)
        os.makedirs(os.path.dirname(full), exist_ok=True)
        with open(full, "w") as f:
            f.write(text)
        return full

    def read(self, path):
        with open(self.path(path)) as f:
            return f.read()

    def run_tool(self, *args, code=0):
        done = subprocess.run([sys.executable, TOOL, *args], env=self.env, capture_output=True, text=True)
        self.assertEqual(done.returncode, code, done.stderr)
        return json.loads(done.stdout) if done.stdout else None

    def test_no_trash_yet(self):
        self.assertEqual(self.run_tool("trash-list"), {"count": 0, "items": []})
        self.run_tool("empty")
        self.assertEqual(self.run_tool("recent"), [])

    def test_list(self):
        for i in range(8):
            self.run_tool("trash", self.make(f"Documents/note {i}.txt"))
        out = self.run_tool("trash-list")
        self.assertEqual(out["count"], 8)
        self.assertEqual(len(out["items"]), 6)
        item = out["items"][0]
        self.assertEqual((item["from"], item["kind"]), (self.path("Documents"), "TXT"))
        self.assertGreater(item["time"], 0)

    def test_odd_names(self):
        names = ["with spaces.txt", "Ελληνικά αρχείο.pdf", "two\nlines", "100% sure%20.txt", "-dash", "#?.png"]
        for name in names:
            self.run_tool("trash", self.make("Downloads/" + name, name))
        items = self.run_tool("trash-list")["items"]
        self.assertEqual(sorted(i["name"] for i in items), sorted(names))
        for item in items:
            self.run_tool("restore", item["id"])
        for name in names:
            self.assertEqual(self.read("Downloads/" + name), name)
        self.assertEqual(sorted(i["name"] for i in self.run_tool("recent")), sorted(names))

    def test_restore_never_overwrites(self):
        for text in ("first", "second"):
            self.run_tool("trash", self.make("Documents/a.txt", text))
        self.make("Documents/a.txt", "newest")
        for item in self.run_tool("trash-list")["items"]:
            self.run_tool("restore", item["id"])
        self.assertEqual(self.read("Documents/a.txt"), "newest")
        self.assertEqual({self.read("Documents/a (restored).txt"), self.read("Documents/a (restored 2).txt")},
                         {"first", "second"})
        self.assertEqual(self.run_tool("trash-list")["count"], 0)

    def test_restore_recreates_folder_and_reads_relative_paths(self):
        self.make(".local/share/Trash/files/old", "kept")
        self.make(".local/share/Trash/info/old.trashinfo",
                  "[Trash Info]\nPath=gone/deep/old%20one\nDeletionDate=2026-01-02T03:04:05\n")
        self.run_tool("restore", "old")
        self.assertEqual(self.read(".local/share/gone/deep/old one"), "kept")

    def test_bad_ids(self):
        self.make("Downloads/a")
        for bad in ("..", ".", "", "../info", "a/b", "missing"):
            self.run_tool("restore", bad, code=1)

    def test_empty_does_not_follow_links(self):
        keep = self.make("keep/precious.txt")
        self.make("Stuff/inside/file")
        os.symlink(self.path("keep"), self.path("Stuff/inside/link"))
        os.symlink(self.path("keep"), self.path("top-link"))
        os.chmod(self.path("Stuff/inside"), 0o500)
        self.run_tool("trash", self.path("Stuff"), self.path("top-link"))
        self.run_tool("empty")
        self.assertTrue(os.path.exists(keep))
        self.assertEqual(os.listdir(os.path.join(self.trash, "files")), [])
        self.assertEqual(os.listdir(os.path.join(self.trash, "info")), [])

    def test_empty_leaves_a_linked_trash_alone(self):
        keep = self.make("keep/precious.txt")
        os.makedirs(self.trash)
        os.symlink(self.path("keep"), os.path.join(self.trash, "files"))
        self.run_tool("empty")
        self.assertTrue(os.path.exists(keep))

    def test_recent(self):
        self.make(".config/user-dirs.dirs", 'XDG_DOWNLOAD_DIR="$HOME/Λήψεις"\n')
        for name, when in (("old.zip", 100), ("new.jpg", 300), (".hidden", 500), ("half.part", 500), ("x.crdownload", 500)):
            os.utime(self.make("Λήψεις/" + name), (when, when))
        os.makedirs(self.path("Λήψεις/folder"))
        os.utime(self.path("Λήψεις/folder"), (50, 50))
        self.make("Documents/my report.pdf")
        marks = "".join(f'<bookmark href="file://{self.home}/{p}" modified="1970-01-01T00:03:20Z" visited="{v}"/>'
                        for p, v in (("Documents/my%20report.pdf", "1970-01-01T00:06:40Z"), ("nowhere", "2026-01-01T00:00:00Z"),
                                     ("%CE%9B%CE%AE%CF%88%CE%B5%CE%B9%CF%82/old.zip", "")))
        self.make(".local/share/recently-used.xbel", f"<xbel>{marks}</xbel>")
        out = self.run_tool("recent")
        self.assertEqual([i["name"] for i in out], ["my report.pdf", "new.jpg", "old.zip", "folder"])
        self.assertEqual([i["time"] for i in out], [400, 300, 200, 50])
        self.assertEqual([i["kind"] for i in out], ["PDF", "JPG", "ZIP", "Folder"])
        self.assertEqual(out[1]["thumb"], out[1]["path"])


if __name__ == "__main__":
    unittest.main()
