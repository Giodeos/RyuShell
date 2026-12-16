pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io

// ============================================================
//  Ryu Shell · Visor de atajos (estado y datos)
//  Se abre con:  qs -p <carpeta> ipc call keybinds toggle   (Super+K)
//  Lee los atajos de scripts/ryu-keybinds list --json cada vez
//  que se abre, así siempre muestra lo último de keybinds.conf.
//  No deja procesos corriendo.
// ============================================================

Singleton {
    id: root

    property bool shown: false
    property string screenName: ""
    property var all: []            // todas las filas, ya preparadas
    property string error: ""

    readonly property string script: Quickshell.shellDir + "/scripts/ryu-keybinds"

    function norm(s) {
        return String(s).toLowerCase().normalize("NFD").replace(/[\u0300-\u036f]/g, "");
    }

    // Convierte lo que entrega ryu-keybinds en filas del visor
    function prepare(list) {
        return list.map(e => {
            const desc = e.desc ?? "";
            const cut = desc.indexOf(": ");
            const func = cut > 0 ? desc.slice(0, cut) : (e.name ?? "");
            const detail = cut > 0 ? desc.slice(cut + 2) : desc;
            const text = [(e.keys ?? []).join(" "), e.name, func, detail, e.note, e.group, e.kind].join(" ");
            return {
                header: false,
                keys: e.keys ?? [],
                func: func,
                detail: detail,
                group: e.group ?? "",
                kind: e.kind ?? "",
                note: e.note ?? "",
                search: root.norm(text).replace(/\+/g, " ")
            };
        });
    }

    // Lista plana para mostrar: títulos de grupo y filas, filtradas por el texto
    function build(text) {
        const words = root.norm(text).split(/\s+/).filter(w => w !== "");
        const out = [];
        let last = "";
        for (const r of root.all) {
            if (!words.every(w => r.search.indexOf(w) >= 0)) continue;
            if (r.group !== last) {
                out.push({ header: true, group: r.group });
                last = r.group;
            }
            out.push(r);
        }
        return out;
    }

    function toggle() {
        if (root.shown) root.close();
        else root.open();
    }

    function open() {
        if (root.shown || query.running) return;
        query.running = true;
    }

    function close() {
        root.shown = false;
    }

    // Primera línea: monitor activo (donde está el mouse); el resto: los atajos en JSON
    Process {
        id: query
        command: ["sh", "-c", "qdbus6 org.kde.KWin /KWin org.kde.KWin.activeOutputName; \"$1\" list --json",
        "sh", root.script]
        stdout: StdioCollector {
            onStreamFinished: {
                const cut = text.indexOf("\n");
                root.screenName = (cut < 0 ? text : text.slice(0, cut)).trim();
                try {
                    root.all = root.prepare(JSON.parse(cut < 0 ? "[]" : text.slice(cut + 1)));
                    root.error = "";
                } catch (e) {
                    root.all = [];
                    root.error = "No se pudo leer la lista de atajos";
                    console.warn("Visor de atajos: JSON ilegible");
                }
                root.shown = true;
            }
        }
    }

    IpcHandler {
        target: "keybinds"
        function toggle(): void { root.toggle(); }
    }
}
