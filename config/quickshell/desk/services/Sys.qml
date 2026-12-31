pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// How busy the computer is. Read often while the system pane is open, rarely for the bar's graph.
Singleton {
    id: root

    property int watchers: 0
    property var history: []
    property real cpu: 0          // 0..1
    property real memUsed: 0      // bytes
    property real memTotal: 0
    property real diskUsed: 0
    property real diskSize: 0
    property real temperature: 0  // 0 when unreadable
    property var busiest: []      // [{ name, cpu }]

    property var last: null
    property string tempPath: ""

    function sample() {
        stat.reload();
        if (!watchers) return;
        mem.reload();
        temp.reload();
        df.running = true;
        ps.running = true;
    }

    onWatchersChanged: if (watchers) sample()

    Timer { interval: root.watchers ? 2000 : 5000; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.sample() }

    FileView {
        id: stat
        path: "/proc/stat"
        onLoaded: {
            const f = text().split("\n")[0].trim().split(/\s+/).slice(1, 9).map(Number);
            const total = f.reduce((a, b) => a + b, 0), idle = f[3] + f[4];
            if (root.last && total > root.last.total) {
                root.cpu = Math.max(0, Math.min(1, 1 - (idle - root.last.idle) / (total - root.last.total)));
                root.history = [...root.history, root.cpu].slice(-48);
            }
            root.last = { total, idle };
        }
    }
    FileView {
        id: mem
        path: "/proc/meminfo"
        onLoaded: {
            const t = text(), kb = k => Number(t.match(new RegExp(k + ":\\s+(\\d+)"))?.[1] ?? 0);
            root.memTotal = kb("MemTotal") * 1024;
            root.memUsed = root.memTotal - kb("MemAvailable") * 1024;
        }
    }
    // The processor's own sensor if there is one, else the first thermal zone.
    Instantiator {
        model: 10
        FileView {
            required property int index
            path: `/sys/class/hwmon/hwmon${index}/name`
            printErrors: false
            onLoaded: if (/^(coretemp|k10temp|zenpower|cpu_thermal)$/.test(text().trim()))
                root.tempPath = `/sys/class/hwmon/hwmon${index}/temp1_input`
        }
    }
    FileView {
        id: temp
        path: root.tempPath || "/sys/class/thermal/thermal_zone0/temp"
        printErrors: false
        onLoaded: root.temperature = Number(text()) / 1000
        onLoadFailed: root.temperature = 0
    }
    Process {
        id: df
        command: ["df", "-B1", "--output=used,size", "/"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = (text.trim().split("\n")[1] ?? "").trim().split(/\s+/).map(Number);
                if (f.length === 2) [root.diskUsed, root.diskSize] = f;
            }
        }
    }
    Process {
        id: ps
        command: ["ps", "-eo", "comm,pcpu", "--sort=-pcpu"]
        stdout: StdioCollector {
            onStreamFinished: {
                const sum = new Map();
                for (const line of text.split("\n").slice(1)) {
                    const m = line.match(/^(.*?)\s+([\d.]+)\s*$/);
                    if (m && m[1] !== "ps") sum.set(m[1], (sum.get(m[1]) ?? 0) + Number(m[2]));
                }
                root.busiest = [...sum].sort((a, b) => b[1] - a[1]).slice(0, 4).map(([name, cpu]) => ({ name, cpu }));
            }
        }
    }
}
