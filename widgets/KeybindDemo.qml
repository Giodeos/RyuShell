import QtQuick
import qs.theme

// Mini pantalla que muestra lo que hace un atajo (detalle del visor).
// Solo se mueve con el detalle abierto.
Item {
    id: demo

    property string kind: ""
    property string arg: ""
    property string name: ""
    property real u: 1
    property bool playing: false
    property string keys: ""            // atajo que se "pulsa" antes de la acción
    property real t: 0                  // avance del ciclo, de 0 a 1
    property int lap: 0                 // vuelta (el lanzador cambia de estilo)

    readonly property real lead: 0.3    // parte del ciclo para pulsar las teclas
    readonly property int keyCount: demo.keys === "" ? 0 : demo.keys.split("+").length
    // Cuántas teclas van pulsadas (-1 = sin animación)
    readonly property int keysDown: {
        if (!demo.playing) return -1;
        if (demo.t >= 0.62) return 0;
        let n = 0;
        for (let i = 0; i < demo.keyCount; i++)
            if (demo.t >= 0.05 + i * 0.2 / demo.keyCount) n++;
        return n;
    }

    readonly property string scene: demo.sceneFor(demo.kind, demo.arg, demo.name)

    width: 420 * demo.u
    height: 236 * demo.u

    onTChanged: screen.requestPaint()
    onSceneChanged: { demo.t = 0; demo.lap = 0; screen.requestPaint(); }
    onKeysChanged: demo.t = 0
    onLapChanged: screen.requestPaint()
    onPlayingChanged: { demo.t = 0; demo.lap = 0; screen.requestPaint(); }

    Timer {
        interval: 33
        repeat: true
        running: demo.playing
        onTriggered: {
            const next = demo.t + 33 / 3700;
            if (next >= 1) demo.lap++;
            demo.t = next % 1;
        }
    }

    // Qué escena corresponde a cada atajo: "escena" o "escena:dato"
    function sceneFor(kind, arg, name) {
        const a = String(arg).toLowerCase();
        const n = String(name).toLowerCase();
        let m;

        if (kind === "kwin" || (kind === "kde" && a.startsWith("kwin/"))) {
            if ((m = a.match(/window to desktop (\d+)/))) return "send:" + m[1];
            if ((m = a.match(/switch to desktop (\d+)/))) return "desk:" + m[1];
            if ((m = a.match(/one desktop to the (left|right)/))) return "slide:" + m[1];
            if ((m = a.match(/krohnkitefocus(left|right|up|down)/))) return "focus:" + m[1];
            if ((m = a.match(/krohnkiteshift(left|right|up|down)/))) return "move:" + m[1];
            if ((m = a.match(/krohnkite(shrink|grow)(width|height)/))) return "size:" + m[1] + " " + m[2];
            const table = [["window close", "close"], ["kill window", "kill"], ["fullscreen", "full"],
                ["window maximize", "max"], ["window minimize", "min"], ["restaurar", "restore"],
                ["togglefloat", "float"], ["floatall", "floatall"], ["above other", "ontop"],
                ["rotate", "rotate"], ["setmaster", "master"], ["show desktop", "showdesk"],
                ["minimizeallothers", "minothers"], ["minimizeall", "minall"],
                ["overview", "overview"], ["grid view", "overview"]];
            for (const row of table)
                if (a.indexOf(row[0]) >= 0) return row[1];
            return "other";
        }

        if (kind === "ryu") {
            if (a.startsWith("panel ")) return a === "panel bar" ? "bar" : "drop:" + a.slice(6);
            const table = [["launcher", "search:center"], ["keybinds", "keys"], ["notifications", "notif"],
                ["overview", "overview"], ["wallpaper next", "wall:next"], ["wallpaper previous", "wall:prev"],
                ["wallpaper rotation", "wall:rot"], ["wallpaper", "picker"], ["displays", "displays"],
                ["power", "power"], ["gaming", "gaming"], ["osd", "volume:up"], ["settings", "settings"]];
            for (const row of table)
                if (a.startsWith(row[0])) return row[1];
            return "other";
        }

        const all = a + " " + n;
        if (kind === "hw" || kind === "nota") {
            if (a.indexOf("super+tab") >= 0) return "overview";
            if (n === "files") return "app:files";
            if (n === "calculator") return "app:calc";
            if (n === "previous") return "media:prev";
            if (n === "play/pause") return "media:play";
            if (n === "next") return "media:next";
            if (n === "mute") return "volume:mute";
            if (n === "volume up") return "volume:up";
            if (n === "volume down") return "volume:down";
            if (n === "win lock") return "winlock";
            if (n.startsWith("record")) return "record";
            if (n === "active window" || n === "select window") return "shot:window";
            if (n === "region") return "shot:region";
            if (n === "full desktop") return "shot:full";
        }
        if (all.indexOf("mangohud") >= 0) return "fps";
        if (a.indexOf("lock session") >= 0) return "lock";
        if (a.indexOf("hibernate") >= 0 || a.indexOf("suspend") >= 0 || a.indexOf("sleep") >= 0) return "sleep";
        if (a.indexOf("increase screen brightness") >= 0) return "bright:up";
        if (a.indexOf("decrease screen brightness") >= 0) return "bright:down";
        if (a.indexOf("keyboard layout") >= 0) return "layout";
        if (a.indexOf("shuffle") >= 0) return "media:shuffle";
        if (a.indexOf("repeat") >= 0) return "media:repeat";
        if (a.indexOf("tv-") >= 0) return "tv";
        if (a.indexOf("ryu-ocr") >= 0) return "ocr";
        if (all.indexOf("bluetooth") >= 0) return "kdewin:bluetooth";
        if (a.indexOf("pulseaudio") >= 0) return "kdewin:sound";
        if (a.indexOf("networkmanagement") >= 0) return "kdewin:network";
        if (a.indexOf("spectacle") >= 0) {
            if (a.indexOf("openwithout") >= 0) return "app:shot";
            return "shot:full";
        }
        if (a.indexOf("krunner") >= 0) return "search:top";
        if (a.indexOf("emojier") >= 0) return "app:emoji";
        if (a.indexOf("kitty") >= 0 || a.indexOf("konsole") >= 0) return "app:term";
        if (a.indexOf("opera") >= 0 || a.indexOf("firefox") >= 0 || a.indexOf("chrom") >= 0) return "app:web";
        if (a.indexOf("dolphin") >= 0) return "app:files";
        if (a.indexOf("spotify") >= 0) return "app:music";
        if (a.indexOf("calc") >= 0) return "app:calc";
        if (a.indexOf("systemsettings") >= 0) return "settings";
        if (kind === "app") return "app:generic";
        return "other";
    }

    Canvas {
        id: screen
        anchors.fill: parent
        antialiasing: true
        onWidthChanged: requestPaint()

        onPaint: {
            const c = getContext("2d");
            c.reset();
            c.scale(width / 420, height / 236);

            const fg = Theme.clockText, hi = Theme.primary, bg = Theme.background;
            const t = Math.max(0, (demo.t - demo.lead) / (1 - demo.lead));
            const parts = demo.scene.split(":");
            const sc = parts[0], arg = parts[1] ?? "";

            function ease(x) { x = Math.max(0, Math.min(1, x)); return x * x * (3 - 2 * x); }
            const p = ease((t - 0.2) / 0.35);          // la acción
            const q = ease((t - 0.62) / 0.2);          // segundo momento
            function mix(a, b, k) { return a + (b - a) * (k === undefined ? p : k); }

            function path(x, y, w, h, r) {
                r = Math.max(0, Math.min(r, w / 2, h / 2));
                c.beginPath();
                c.moveTo(x + r, y);
                c.arcTo(x + w, y, x + w, y + h, r);
                c.arcTo(x + w, y + h, x, y + h, r);
                c.arcTo(x, y + h, x, y, r);
                c.arcTo(x, y, x + w, y, r);
                c.closePath();
            }
            function box(x, y, w, h, color, al, r) {
                if (w <= 0 || h <= 0 || al <= 0) return;
                c.globalAlpha = al; c.fillStyle = color;
                path(x, y, w, h, r === undefined ? 6 : r); c.fill();
                c.globalAlpha = 1;
            }
            function line(x, y, w, h, color, al, r, lw) {
                if (w <= 0 || h <= 0 || al <= 0) return;
                c.globalAlpha = al; c.strokeStyle = color; c.lineWidth = lw ?? 2;
                path(x, y, w, h, r === undefined ? 6 : r); c.stroke();
                c.globalAlpha = 1;
            }
            function dot(x, y, r, color, al) {
                c.globalAlpha = al; c.fillStyle = color;
                c.beginPath(); c.arc(x, y, r, 0, Math.PI * 2); c.fill();
                c.globalAlpha = 1;
            }
            function stroke(pts, color, al, lw) {
                c.globalAlpha = al; c.strokeStyle = color; c.lineWidth = lw ?? 3;
                c.beginPath(); c.moveTo(pts[0], pts[1]);
                for (let i = 2; i < pts.length; i += 2) c.lineTo(pts[i], pts[i + 1]);
                c.stroke(); c.globalAlpha = 1;
            }
            function text(s, x, y, size, color, al) {
                c.globalAlpha = al ?? 1; c.fillStyle = color ?? fg;
                c.font = "bold " + size + "px sans-serif";
                c.textAlign = "center"; c.textBaseline = "middle";
                c.fillText(s, x, y); c.globalAlpha = 1;
            }
            // Ventana: fondo, barra de título y borde si está activa
            function win(x, y, w, h, active, al, mark) {
                al = al ?? 1;
                if (w < 4 || h < 4 || al <= 0) return;
                box(x, y, w, h, bg, al);
                box(x, y, w, h, fg, 0.10 * al);
                box(x, y, w, Math.min(14, h), active ? hi : fg, (active ? 0.55 : 0.16) * al);
                line(x, y, w, h, active ? hi : fg, (active ? 0.95 : 0.25) * al);
                if (mark !== undefined) text(mark, x + w / 2, y + h / 2 + 6, Math.min(30, h / 2), fg, 0.8 * al);
            }
            function panel(x, y, w, h, al) {
                box(x, y, w, h, bg, al, 12);
                box(x, y, w, h, fg, 0.09 * al, 12);
                line(x, y, w, h, hi, 0.8 * al, 12);
            }
            function bar(off, al) {
                box(8, 8 - off, 404, 12, fg, 0.22 * (al ?? 1), 4);
                box(14, 11 - off, 22, 6, hi, al ?? 1, 2);
                for (let i = 0; i < 3; i++) box(372 + i * 12, 11 - off, 7, 6, fg, 0.5 * (al ?? 1), 2);
            }
            function lock(x, y, s, open, color) {
                c.strokeStyle = color; c.lineWidth = 5 * s; c.globalAlpha = 1;
                c.beginPath(); c.arc(x, y - 10 * s - open * 10 * s, 15 * s, Math.PI, 0); c.stroke();
                stroke([x - 15 * s, y - 10 * s - open * 10 * s, x - 15 * s, y], color, 1, 5 * s);
                stroke([x + 15 * s, y - 10 * s - open * 10 * s, x + 15 * s, y - open * 14 * s], color, 1, 5 * s);
                box(x - 24 * s, y - 4 * s, 48 * s, 36 * s, color, 1, 7 * s);
                dot(x, y + 12 * s, 5 * s, bg, 1);
            }
            function glyph(g, x, y, s) {
                if (g === "network") {
                    for (let i = 1; i <= 3; i++) {
                        c.globalAlpha = p * 3 >= i - 0.6 ? 1 : 0.25; c.strokeStyle = hi; c.lineWidth = 5 * s;
                        c.beginPath(); c.arc(x, y + 18 * s, i * 13 * s, -Math.PI * 0.75, -Math.PI * 0.25); c.stroke();
                    }
                    c.globalAlpha = 1; dot(x, y + 18 * s, 5 * s, hi, 1);
                } else if (g === "bluetooth") {
                    stroke([x - 13 * s, y - 12 * s, x + 13 * s, y + 13 * s, x, y + 26 * s, x, y - 26 * s,
                            x + 13 * s, y - 13 * s, x - 13 * s, y + 12 * s], hi, 1, 4 * s);
                } else if (g === "sound") {
                    box(x - 22 * s, y - 8 * s, 12 * s, 16 * s, hi, 1, 2);
                    stroke([x - 12 * s, y - 8 * s, x + 2 * s, y - 20 * s, x + 2 * s, y + 20 * s, x - 12 * s, y + 8 * s], hi, 1, 4 * s);
                    for (let i = 1; i <= 2; i++) {
                        c.globalAlpha = p * 2 >= i - 0.6 ? 1 : 0.25; c.strokeStyle = hi; c.lineWidth = 4 * s;
                        c.beginPath(); c.arc(x + 4 * s, y, i * 11 * s, -0.8, 0.8); c.stroke(); c.globalAlpha = 1;
                    }
                }
            }

            function hex(x, y, r, color, al, edge) {
                if (r <= 1 || al <= 0) return;
                c.beginPath();
                for (let i = 0; i < 6; i++) {
                    const a = i * Math.PI / 3;
                    if (i === 0) c.moveTo(x + r * Math.cos(a), y + r * Math.sin(a));
                    else c.lineTo(x + r * Math.cos(a), y + r * Math.sin(a));
                }
                c.closePath();
                c.globalAlpha = al; c.fillStyle = color; c.fill();
                if (edge !== undefined) {
                    c.globalAlpha = edge; c.strokeStyle = hi; c.lineWidth = 2; c.stroke();
                }
                c.globalAlpha = 1;
            }
            // Las ventanas se van y queda solo el fondo, con la barra
            function clearDesk(withBar) {
                box(0, 0, 420, 236, hi, 0.10, 0);
                stroke([0, 214, 110, 160, 190, 204, 300, 140, 420, 200], hi, 0.22, 3);
                const k = ease(t / 0.3);
                if (withBar !== false) bar(0);
                win(14 - 30 * k, 28, 193, 194, false, 1 - k);
                win(213 + 30 * k, 28, 193, 194, true, 1 - k);
                box(0, 22, 420, 214, bg, 0.45 * k, 0);
            }
            function logo(x, y, r, al) {
                if (al <= 0) return;
                dot(x, y, r, bg, al);
                c.globalAlpha = al; c.strokeStyle = hi; c.lineWidth = 3;
                c.beginPath(); c.arc(x, y, r, 0, 6.283); c.stroke(); c.globalAlpha = 1;
                text("龍", x, y + 1, r * 1.1, hi, al);
            }
            function screenIcon(x, y, w, al, filled) {
                line(x - w / 2, y - w * 0.32, w, w * 0.6, fg, al, 2, 1.5);
                if (filled) box(x - w / 2 + 2, y - w * 0.32 + 2, w - 4, w * 0.6 - 4, fg, al, 1);
                box(x - 2, y + w * 0.3, 4, 4, fg, al, 0);
            }

            // Pantalla
            box(0, 0, 420, 236, bg, 1, 16);
            box(0, 0, 420, 236, fg, 0.04, 16);
            line(1, 1, 418, 234, fg, 0.22, 15);
            c.save();
            path(3, 3, 414, 230, 13); c.clip();
            c.globalAlpha = 1;

            const L = [14, 28, 193, 194], R = [213, 28, 193, 194];
            const two = () => { win(...L, false); win(...R, true); };

            if (sc === "close" || sc === "kill") {
                bar(0); win(...L, false);
                const k = sc === "kill" ? q : p;
                win(213 + 96 * k, 28 + 97 * k, 193 * (1 - k), 194 * (1 - k), true, 1 - k);
                if (sc === "kill" && p > 0 && k < 1) {
                    stroke([275, 95, 345, 165], hi, p * (1 - k), 9);
                    stroke([345, 95, 275, 165], hi, p * (1 - k), 9);
                } else if (sc === "close") {
                    text("✕", 394, 36, 14, fg, 1 - ease(t / 0.3));
                }
            } else if (sc === "full") {
                bar(0, 1 - p);
                win(mix(100, 3), mix(55, 3), mix(220, 414), mix(130, 230), true);
            } else if (sc === "max") {
                bar(0);
                win(mix(100, 10), mix(55, 24), mix(220, 400), mix(130, 204), true);
            } else if (sc === "min" || sc === "restore") {
                bar(0);
                const k = sc === "min" ? p : 1 - p;
                win(mix(100, 190, k), mix(55, 8, k), mix(220, 40, k), mix(130, 12, k), true, 1 - 0.6 * k);
                box(190, 8, 40, 12, hi, ease((k - 0.7) / 0.3), 3);
            } else if (sc === "float") {
                bar(0); win(14, 28, mix(193, 392), 194, false);
                win(mix(213, 110), mix(28, 60), mix(193, 200), mix(194, 130), true);
            } else if (sc === "floatall") {
                bar(0);
                win(mix(14, 40), mix(28, 34), mix(126, 180), mix(194, 120), false);
                win(mix(147, 120), mix(28, 66), mix(126, 180), mix(194, 120), false);
                win(mix(280, 200), mix(28, 98), mix(126, 180), mix(194, 120), true);
            } else if (sc === "ontop") {
                bar(0);
                if (p < 0.5) { win(70, 45, 190, 130, false, 1, "A"); win(160, 90, 190, 130, true, 1, "B"); }
                else {
                    win(160, 90, 190, 130, false, 1, "B"); win(70, 45, 190, 130, true, 1, "A");
                    dot(244, 52, 9, fg, q); text("▲", 244, 52, 11, bg, q);
                }
            } else if (sc === "rotate") {
                bar(0);
                win(14, 28, mix(193, 392), mix(194, 95), false);
                win(mix(213, 14), mix(28, 127), mix(193, 392), mix(194, 95), true);
            } else if (sc === "master") {
                bar(0);
                win(mix(14, 281), 28, mix(260, 125), 194, false, 1, "A");
                win(mix(281, 14), 28, mix(125, 260), 194, true, 1, "B");
            } else if (sc === "showdesk") {
                text("escritorio", 210, 125, 18, fg, 0.4 * p);
                bar(0);
                win(mix(14, -200), 28, 193, 194, false);
                win(mix(213, 426), 28, 193, 194, true);
            } else if (sc === "minall" || sc === "minothers") {
                bar(0);
                const pos = [[14, 28], [147, 28], [280, 28]];
                for (let i = 0; i < 3; i++) {
                    const stay = sc === "minothers" && i === 1;
                    if (stay) win(pos[i][0], pos[i][1], 126, 194, true);
                    else win(mix(pos[i][0], 160 + i * 36), mix(28, 8), mix(126, 28), mix(194, 12), i === 1, 1 - 0.5 * p);
                }
            } else if (sc === "focus") {
                bar(0);
                const g = { left: [1, 0], right: [0, 1], up: [2, 0], down: [0, 2] }[arg];
                const pos = [[14, 28], [213, 28], [14, 127]];
                const active = p < 0.5 ? g[0] : g[1];
                const n = (arg === "up" || arg === "down") ? [0, 1, 2] : [0, 1];
                if (arg === "up" || arg === "down") {
                    win(14, 28, 392, 95, active === 0); win(14, 127, 392, 95, active === 2);
                } else {
                    win(...L, active === 0); win(...R, active === 1);
                }
            } else if (sc === "move") {
                bar(0);
                if (arg === "left" || arg === "right") {
                    const from = arg === "left" ? 213 : 14, to = arg === "left" ? 14 : 213;
                    win(mix(to, from), 28, 193, 194, false, 1, "B");
                    win(mix(from, to), 28, 193, 194, true, 1, "A");
                } else {
                    const from = arg === "up" ? 127 : 28, to = arg === "up" ? 28 : 127;
                    win(14, mix(to, from), 392, 95, false, 1, "B");
                    win(14, mix(from, to), 392, 95, true, 1, "A");
                }
            } else if (sc === "size") {
                bar(0);
                const how = arg.split(" "), grow = how[0] === "grow";
                const a = grow ? 0.38 : 0.68, b = grow ? 0.68 : 0.38;
                if (how[1] === "width") {
                    const w = mix(388 * a, 388 * b);
                    win(14, 28, w, 194, true); win(18 + w, 28, 388 - w, 194, false);
                } else {
                    const h = mix(190 * a, 190 * b);
                    win(14, 28, 392, h, true); win(14, 32 + h, 392, 190 - h, false);
                }
            } else if (sc === "desk" || sc === "send") {
                const n = parseInt(arg);
                const cur = n === 1 ? 2 : 1;
                function pills(active) {
                    for (let i = 1; i <= 10; i++) {
                        const x = 24 + (i - 1) * 38;
                        box(x, 196, 30, 26, i === active ? hi : fg, i === active ? 1 : 0.16, 6);
                        text(String(i), x + 15, 210, 13, i === active ? bg : fg);
                    }
                }
                if (sc === "desk") {
                    win(mix(80, 80 - 420), 30, 260, 145, true, 1, String(cur));
                    win(mix(500, 80), 30, 260, 145, true, 1, String(n));
                    pills(p < 0.5 ? cur : n);
                } else {
                    pills(cur);
                    const tx = 24 + (n - 1) * 38;
                    win(mix(80, tx), mix(30, 196), mix(260, 30), mix(145, 26), true, 1);
                    line(tx - 3, 193, 36, 32, hi, q, 8, 3);
                }
            } else if (sc === "slide") {
                const d = arg === "left" ? 1 : -1;
                win(mix(80, 80 + 420 * d), 35, 260, 150, true, 1, "2");
                win(mix(80 - 420 * d, 80), 35, 260, 150, true, 1, arg === "left" ? "1" : "3");
                for (let i = 0; i < 3; i++)
                    dot(188 + i * 22, 210, 6, (p < 0.5 ? 1 : (arg === "left" ? 0 : 2)) === i ? hi : fg, 0.9);
            } else if (sc === "overview") {
                bar(0); two();
                box(0, 22, 420, 214, bg, 0.4 * p, 0);
                const h = 188 * p;
                panel(36, 16, 348, h, p > 0 ? 1 : 0);
                c.save(); path(36, 16, 348, h, 12); c.clip();
                const sel = q > 0 ? Math.floor(q * 2.9) : 0;
                for (let i = 0; i < 10; i++) {
                    const x = 48 + (i % 5) * 66, y = 36 + Math.floor(i / 5) * 48;
                    box(x, y, 62, 44, fg, 0.10, 5);
                    line(x, y, 62, 44, i === sel ? hi : fg, i === sel ? 1 : 0.2, 5);
                    if (i === 0) { box(x + 5, y + 6, 25, 32, hi, 0.7, 3); box(x + 33, y + 6, 24, 32, fg, 0.3, 3); }
                    if (i === 1 || i === 5) box(x + 5, y + 6, 52, 32, fg, 0.3, 3);
                    dot(x + 8, y + 8, 6, bg, 0.9); text(String((i + 1) % 10), x + 8, y + 9, 9, fg);
                }
                text("Minimizadas", 82, 144, 11, fg, 0.7);
                for (let i = 0; i < 3; i++) box(48 + i * 36, 154, 30, 30, fg, 0.18, 6);
                c.restore(); c.globalAlpha = 1;
            } else if (sc === "search" && arg === "center") {
                clearDesk();
                const style = demo.lap % 3;
                const sel = Math.floor(q * 2.9);
                if (style === 0) {          // Anillos
                    for (let i = 0; i < 6; i++) {
                        const k = ease((t - 0.2 - i * 0.035) / 0.2);
                        const a = -Math.PI / 2 + i * Math.PI / 3;
                        const x = 210 + 76 * k * Math.cos(a), y = 128 + 76 * k * Math.sin(a);
                        const on = q > 0 && i === sel;
                        hex(x, y, (on ? 33 : 29) * k, on ? hi : bg, k, 0.9 * k);
                        box(x - 9, y - 9, 18, 18, on ? bg : hi, 0.85 * k, 5);
                    }
                    logo(210, 128, 30, p);
                } else if (style === 1) {   // Cuadrícula
                    panel(140, 30, 140, 22, p);
                    for (let i = 0; i < 16; i++) {
                        const k = ease((t - 0.2 - i * 0.012) / 0.2);
                        const x = 118 + (i % 4) * 48, y = 62 + Math.floor(i / 4) * 42;
                        const on = q > 0 && i === sel + 4;
                        box(x, y + 14 * (1 - k), 40, 34, on ? hi : fg, on ? k : 0.14 * k, 10);
                        box(x + 12, y + 9 + 14 * (1 - k), 16, 16, on ? bg : hi, 0.85 * k, 5);
                    }
                } else {                    // Nodos
                    const nodes = [[110, 72], [306, 66], [92, 160], [318, 164], [210, 200], [210, 52]];
                    for (let i = 0; i < 6; i++) {
                        const k = ease((t - 0.2 - i * 0.035) / 0.2);
                        const x = 210 + (nodes[i][0] - 210) * k, y = 126 + (nodes[i][1] - 126) * k;
                        const on = q > 0 && i === sel;
                        stroke([210, 126, x, y], hi, (on ? 1 : 0.4) * k, on ? 3 : 2);
                        hex(x, y, (on ? 25 : 21) * k, on ? hi : bg, k, 0.9 * k);
                        dot(x, y, 6 * k, on ? bg : hi, k);
                    }
                    hex(210, 126, 30 * p, bg, p, p);
                    logo(210, 126, 20, p);
                }
                for (let i = 0; i < 3; i++)
                    hex(194 + i * 16, 222, 5, i === style ? hi : fg, p * (i === style ? 1 : 0.4));
            } else if (sc === "search") {
                bar(0); two();
                box(3, 3, 414, 230, bg, 0.35 * p, 0);
                const y = mix(-50, 6);
                panel(80, y, 260, 34, 1);
                text("▌", 102 + 6 * Math.floor(q * 4), y + 17, 14, hi);
                for (let i = 0; i < 3; i++)
                    panel(80, y + 38 + i * 32, 260, 28, ease((t - 0.45 - i * 0.07) / 0.15));
            } else if (sc === "keys") {
                bar(0); two();
                box(3, 3, 414, 230, bg, 0.55 * p, 0);
                panel(60, mix(60, 34), 300, 180, p);
                for (let i = 0; i < 4; i++) {
                    const y = mix(60, 34) + 20 + i * 38;
                    box(80, y, 34, 24, hi, p, 5); box(120, y, 24, 24, hi, p, 5);
                    box(165, y + 8, 170 - i * 18, 8, fg, 0.5 * p, 3);
                }
            } else if (sc === "notif") {
                bar(0); win(...L, false); win(...R, false);
                const x = mix(424, 260);
                panel(x, 24, 152, 204, 1);
                for (let i = 0; i < 3; i++) {
                    box(x + 10, 36 + i * 62, 132, 52, fg, 0.12);
                    dot(x + 28, 62 + i * 62, 10, hi, 1);
                    box(x + 46, 52 + i * 62, 80, 7, fg, 0.6, 3);
                    box(x + 46, 68 + i * 62, 56, 6, fg, 0.3, 3);
                }
            } else if (sc === "drop" || sc === "kdewin") {
                bar(0);
                let x = 230, y = 24, w = 176, h = mix(0, 180), al = 1;
                if (sc === "kdewin") {
                    w = 260; x = 80; h = 170; y = mix(60, 40); al = p;
                    win(x, y, w, h, true, al);
                } else {
                    panel(x, y, w, h, p > 0 ? 1 : 0);
                }
                c.save(); path(x, y + (sc === "kdewin" ? 14 : 0), w, h, 8); c.clip();
                const cx = x + w / 2;
                if (arg === "calendar") {
                    for (let r = 0; r < 4; r++)
                        for (let k = 0; k < 7; k++)
                            box(x + 12 + k * 22, y + 50 + r * 30, 18, 20, r === 1 && k === 3 ? hi : fg, r === 1 && k === 3 ? 1 : 0.18, 4);
                    box(x + 40, y + 18, 96, 12, fg, 0.6, 4);
                } else if (arg === "tray") {
                    for (let r = 0; r < 2; r++)
                        for (let k = 0; k < 3; k++)
                            box(x + 20 + k * 50, y + 30 + r * 54, 36, 36, (k + r) % 2 ? fg : hi, (k + r) % 2 ? 0.35 : 0.85, 10);
                } else if (arg === "system") {
                    for (let i = 0; i < 4; i++) {
                        box(x + 18, y + 30 + i * 38, 140, 10, fg, 0.18, 4);
                        box(x + 18, y + 30 + i * 38, mix(10, [100, 60, 120, 80][i], q), 10, hi, 1, 4);
                    }
                } else {
                    glyph(arg, cx, y + 54, 1);
                    for (let i = 0; i < 3; i++) {
                        box(x + 18, y + 104 + i * 22, w - 36, 15, fg, 0.13, 4);
                        dot(x + 30, y + 111.5 + i * 22, 4, i === 0 ? hi : fg, 0.9);
                    }
                }
                c.restore(); c.globalAlpha = 1;
            } else if (sc === "bar") {
                const y = mix(28, 10);
                win(14, y, 193, 222 - y, false); win(213, y, 193, 222 - y, true);
                bar(26 * p);
            } else if (sc === "wall") {
                function paper(dx, which) {
                    c.save(); c.translate(dx, 0);
                    const al = [0.30, 0.55, 0.16][which];
                    box(0, 0, 420, 236, hi, al * 0.6, 0);
                    dot([320, 110, 210][which], [70, 80, 60][which], 34, fg, 0.55);
                    stroke([0, 236, [120, 220, 80][which], [110, 130, 150][which], 260, 200,
                            [340, 330, 300][which], [140, 90, 120][which], 420, 236], hi, 0.9, 4);
                    c.restore();
                }
                if (arg === "rot") {
                    paper(0, t < 0.33 ? 0 : (t < 0.66 ? 1 : 2));
                    c.strokeStyle = fg; c.lineWidth = 7; c.globalAlpha = 0.9;
                    c.beginPath(); c.arc(210, 120, 34, t * 6.283, t * 6.283 + 4.6); c.stroke(); c.globalAlpha = 1;
                    const e = t * 6.283 + 4.6;
                    dot(210 + 34 * Math.cos(e), 120 + 34 * Math.sin(e), 9, fg, 1);
                } else {
                    const d = arg === "next" ? -1 : 1;
                    paper(420 * d * p, 0);
                    paper(-420 * d * (1 - p), arg === "next" ? 1 : 2);
                    text(arg === "next" ? "▶" : "◀", 210, 190, 24, fg, p * (1 - q));
                }
                bar(0);
            } else if (sc === "picker") {
                clearDesk();
                const y = mix(250, 66), mv = q;
                for (let i = -2; i <= 3; i++) {
                    const pos = i - mv, d = Math.min(1, Math.abs(pos));
                    const w = 170 - 112 * d, h = 108 - 30 * d;
                    const x = 210 + pos * 74 + (pos < 0 ? -1 : 1) * d * 42 - w / 2;
                    if (Math.abs(pos) > 2.2) continue;
                    box(x, y + (108 - h) / 2, w, h, bg, p);
                    box(x, y + (108 - h) / 2, w, h, hi, p * (0.22 + 0.13 * ((i + 6) % 4)));
                    if (d < 0.5) line(x, y + (108 - h) / 2, w, h, fg, p, 8, 2);
                }
                panel(160, mix(260, 196), 100, 22, p);
            } else if (sc === "power") {
                clearDesk(false);
                const sel = Math.floor(q * 2.9);
                const icons = ["⏻", "↻", "☾", "❄", "⇥", ""];
                for (let i = 0; i < 6; i++) {
                    const k = ease((t - 0.2 - i * 0.03) / 0.25);
                    const a = -Math.PI / 2 + i * Math.PI / 3 - (1 - k) * 2.6;
                    const x = 210 + 82 * k * Math.cos(a), y = 118 + 82 * k * Math.sin(a);
                    const on = q > 0 && i === sel;
                    hex(x, y, (on ? 29 : 24) * k, on ? hi : bg, k, 0.9 * k);
                    if (i < 5) text(icons[i], x, y + 1, 21, on ? bg : hi, k);
                    else if (k > 0.5) lock(x, y - 1, 0.36, 0, on ? bg : hi);
                }
                logo(210, 118, 34, p);
            } else if (sc === "displays") {
                clearDesk();
                const sel = q < 0.5 ? 0 : 3;
                for (let i = 0; i < 6; i++) {
                    const k = ease((t - 0.2 - i * 0.035) / 0.2);
                    const x = 210 + (58 + (i % 3) * 76 + 76 - 210) * k;
                    const y = 126 + (i < 3 ? -40 : 40) * k;
                    const on = q > 0 && i === sel;
                    hex(x, y, (on ? 36 : 33) * k, bg, k, (on ? 1 : 0.45) * k);
                    if (on) hex(x, y, 33, hi, 0.45);
                    if (i === 0) screenIcon(x, y - 2, 26, k, true);
                    else if (i === 1) screenIcon(x, y - 2, 26, k, false);
                    else if (i === 2) { screenIcon(x - 8, y - 6, 20, k, true); screenIcon(x + 8, y + 4, 20, k, true); }
                    else if (i === 3) { screenIcon(x - 12, y - 2, 20, k, false); screenIcon(x + 12, y - 2, 20, k, true); }
                    else if (i === 4) { screenIcon(x - 12, y - 2, 20, k, true); screenIcon(x + 12, y - 2, 20, k, false); }
                    else text("✕", x, y, 20, fg, k);
                }
            } else if (sc === "lock") {
                bar(0); two();
                box(3, 3, 414, 230, bg, 0.85 * ease(t / 0.3), 0);
                lock(210, 110, 1.3, 1 - p, hi);
            } else if (sc === "sleep") {
                bar(0); two();
                box(3, 3, 414, 230, bg, 0.92 * p, 0);
                dot(200, 122, 34, hi, p); dot(216, 110, 30, bg, p);
                for (let i = 0; i < 3; i++)
                    text("z", 244 + i * 22, 100 - i * 22 - q * 8, 16 + i * 6, fg, ease((t - 0.45 - i * 0.1) / 0.15));
            } else if (sc === "gaming") {
                bar(26 * p);
                win(mix(14, -200), 28, 193, 194, false, 1 - p); win(mix(213, 426), 28, 193, 194, false, 1 - p);
                const s = mix(0.5, 1);
                box(210 - 80 * s, 118 - 38 * s, 160 * s, 76 * s, hi, p, 36 * s);
                box(210 - 56 * s, 118 - 5 * s, 30 * s, 10 * s, bg, p, 2); box(210 - 46 * s, 118 - 15 * s, 10 * s, 30 * s, bg, p, 2);
                dot(210 + 34 * s, 110, 8 * s, bg, p); dot(210 + 54 * s, 126, 8 * s, bg, p);
                text("MODO JUEGO", 210, 192, 16, fg, q);
            } else if (sc === "volume") {
                bar(0); two();
                const v = arg === "up" ? mix(0.35, 0.85) : arg === "down" ? mix(0.85, 0.35) : mix(0.7, 0);
                panel(346, 40, 52, 170, 1);
                box(366, 56, 12, 112, fg, 0.2, 5);
                box(366, 168 - 112 * v, 12, 112 * v, hi, 1, 5);
                dot(372, 168 - 112 * v, 11, fg, 1);
                glyph("sound", 370, 190, 0.55);
                if (arg === "mute") stroke([356, 178, 390, 202], fg, p, 4);
            } else if (sc === "bright") {
                const v = arg === "up" ? mix(0.25, 1) : mix(1, 0.25);
                two();
                box(3, 3, 414, 230, bg, 0.75 * (1 - v), 0);
                panel(150, 70, 120, 96, 1);
                dot(210, 112, 14 + 6 * v, hi, 1);
                for (let i = 0; i < 8; i++) {
                    const a = i * Math.PI / 4;
                    stroke([210 + 26 * Math.cos(a), 112 + 26 * Math.sin(a),
                            210 + (28 + 12 * v) * Math.cos(a), 112 + (28 + 12 * v) * Math.sin(a)], hi, 0.3 + 0.7 * v, 3);
                }
                text(arg === "up" ? "+" : "−", 254, 152, 22, fg);
            } else if (sc === "media") {
                bar(0);
                panel(60, 46, 300, 160, 1);
                const moving = arg === "next" ? -1 : arg === "prev" ? 1 : 0;
                const dx = moving * 24 * Math.sin(p * Math.PI);
                box(80 + dx, 66, 70, 70, hi, arg === "next" || arg === "prev" ? 0.35 + 0.65 * Math.abs(1 - 2 * p) : 0.8, 8);
                box(170 + dx, 80, 150, 11, fg, 0.7, 4); box(170 + dx, 104, 100, 8, fg, 0.35, 3);
                const playing = arg !== "play" || p < 0.5;
                box(80, 152, 260, 6, fg, 0.2, 3);
                box(80, 152, 260 * (0.15 + 0.4 * (arg === "play" ? Math.min(t, 0.4) : t)), 6, hi, 1, 3);
                text("⏮", 170, 182, 20, arg === "prev" ? hi : fg);
                text(playing ? "⏸" : "▶", 210, 182, 22, arg === "play" ? hi : fg);
                text("⏭", 250, 182, 20, arg === "next" ? hi : fg);
                if (arg === "shuffle") text("⇄", 100, 182, mix(18, 30), p > 0.5 ? hi : fg);
                if (arg === "repeat") {
                    text("↻", 320, 182, mix(20, 32), p > 0.5 ? hi : fg);
                    text("1", 336, 172, 12, hi, q);
                }
            } else if (sc === "app") {
                bar(0);
                const k = 0.4 + 0.6 * p, w = 280 * k, h = 176 * k;
                const x = 210 - w / 2, y = 122 - h / 2;
                win(x, y, w, h, true, p);
                c.save(); c.translate(210, 128); c.scale(k, k); c.translate(-210, -128); c.globalAlpha = 1;
                if (arg === "term") {
                    stroke([100, 76, 114, 86, 100, 96], hi, p, 4);
                    box(124, 92, 14 + 110 * q, 7, fg, 0.8 * p, 2);
                    box(100, 116, 120, 7, fg, 0.3 * p, 2); box(100, 136, 170, 7, fg, 0.3 * p, 2);
                } else if (arg === "web") {
                    box(100, 70, 220, 20, fg, 0.18 * p, 10);
                    dot(210, 144, 40, hi, 0.25 * p);
                    c.strokeStyle = hi; c.lineWidth = 3; c.globalAlpha = p;
                    c.beginPath(); c.arc(210, 144, 40, 0, 6.283); c.stroke();
                    c.beginPath(); c.ellipse(192, 104, 36, 80); c.stroke(); c.globalAlpha = 1;
                    stroke([170, 144, 250, 144], hi, p, 3);
                } else if (arg === "files") {
                    for (let i = 0; i < 6; i++) {
                        const fx = 104 + (i % 3) * 78, fy = 82 + Math.floor(i / 3) * 60;
                        box(fx, fy, 24, 12, hi, p, 3); box(fx, fy + 7, 52, 34, hi, 0.85 * p, 5);
                    }
                } else if (arg === "music") {
                    for (let i = 0; i < 9; i++) {
                        const v = 20 + 50 * Math.abs(Math.sin(t * 9 + i * 1.3));
                        box(116 + i * 22, 170 - v, 12, v, hi, p, 4);
                    }
                } else if (arg === "calc") {
                    box(130, 70, 160, 26, fg, 0.18 * p, 6);
                    text(q > 0.3 ? "42" : "6×7", 262, 84, 16, fg, p);
                    for (let i = 0; i < 12; i++)
                        box(130 + (i % 4) * 42, 104 + Math.floor(i / 4) * 30, 34, 23, i % 4 === 3 ? hi : fg, (i % 4 === 3 ? 0.9 : 0.25) * p, 6);
                } else if (arg === "emoji") {
                    for (let i = 0; i < 6; i++) {
                        const ex = 128 + (i % 3) * 82, ey = 100 + Math.floor(i / 3) * 56;
                        const r = i === 1 ? 20 + 5 * q : 20;
                        dot(ex, ey, r, hi, (i === 1 ? 1 : 0.45) * p);
                        dot(ex - 7, ey - 5, 3, bg, p); dot(ex + 7, ey - 5, 3, bg, p);
                        stroke([ex - 9, ey + 6, ex, ey + 11, ex + 9, ey + 6], bg, p, 3);
                    }
                } else if (arg === "shot") {
                    line(150, 90, 120, 90, hi, p, 6, 3); dot(210, 135, 20, hi, p); dot(210, 135, 9, bg, p);
                } else {
                    box(182, 106, 56, 56, hi, p, 14);
                }
                c.restore(); c.globalAlpha = 1;
            } else if (sc === "settings") {
                bar(0);
                win(70, mix(60, 34), 280, 180, true, p);
                const y = mix(60, 34);
                for (let i = 0; i < 4; i++) {
                    box(90, y + 34 + i * 34, 60, 16, fg, (i === 0 ? 0.45 : 0.18) * p, 5);
                    box(170, y + 40 + i * 34, 150, 5, fg, 0.25 * p, 2);
                    dot(i % 2 ? mix(300, 210, q) : mix(195, 285, q), y + 42 + i * 34, 8, hi, p);
                }
            } else if (sc === "shot") {
                bar(0); two();
                if (arg === "region") {
                    const w = 220 * p, h = 120 * p;
                    box(100, 60, w, h, hi, 0.2, 0);
                    c.setLineDash([8, 6]); line(100, 60, w, h, fg, 1, 0, 3); c.setLineDash([]);
                    box(3, 3, 414, 230, fg, q > 0 && q < 0.6 ? 0.55 : 0, 0);
                } else {
                    const t0 = arg === "window" ? [213, 28, 193, 194] : [6, 6, 408, 224];
                    line(t0[0], t0[1], t0[2], t0[3], hi, p, 8, 5);
                    box(t0[0], t0[1], t0[2], t0[3], fg, p >= 1 ? 0.7 * (1 - q) : 0, 8);
                }
                box(150, mix(250, 190, q), 120, 34, bg, q, 8);
                text("✓ capturada", 210, mix(266, 207, q), 14, hi, q);
            } else if (sc === "record") {
                bar(0); two();
                c.setLineDash([8, 6]); line(60, 46, 300, 150, fg, p, 0, 3); c.setLineDash([]);
                const on = Math.floor(t * 8) % 2 === 0;
                box(160, 196, 100, 30, bg, p, 15);
                dot(180, 211, 8, "#ff4d5e", on ? p : 0.3 * p);
                text("REC", 222, 212, 15, fg, p);
            } else if (sc === "ocr") {
                win(40, 34, 250, 130, false);
                for (let i = 0; i < 3; i++) box(60, 70 + i * 24, 190 - i * 40, 9, fg, 0.7, 3);
                c.setLineDash([8, 6]); line(52, 60, 216 * p, 84 * p, hi, 1, 0, 3); c.setLineDash([]);
                panel(mix(120, 260), mix(100, 150), 120, 62, q);
                text("Aa", mix(180, 320), mix(132, 182), 26, hi, q);
            } else if (sc === "fps") {
                win(14, 14, 392, 208, false);
                stroke([30, 200, 120, 130, 190, 180, 270, 110, 390, 190], fg, 0.3, 4);
                const x = mix(-150, 26);
                panel(x, 36, 130, 80, 1);
                text("FPS " + (138 + Math.floor(t * 12) % 7), x + 65, 58, 18, hi);
                stroke([x + 14, 96, x + 40, 86, x + 62, 100, x + 88, 82, x + 116, 92], fg, 0.8, 2);
            } else if (sc === "tv") {
                const on = t < 0.6 ? p : 1 - q;
                line(90, 46, 240, 136, fg, 0.7, 8, 4);
                box(94, 50, 232, 128, hi, 0.5 * on, 6);
                box(170, 182, 80, 9, fg, 0.5, 3);
                text(on > 0.5 ? "TV encendido" : "TV apagado", 210, 114, 18, fg);
                dot(312, 196, 6, on > 0.5 ? hi : fg, on > 0.5 ? 1 : 0.3);
            } else if (sc === "layout") {
                win(60, 40, 300, 100, true);
                text(p < 0.5 ? "ñ ; ¿" : "; : /", 210, 100, 30, fg);
                panel(150, 156, 120, 54, 1);
                text(p < 0.5 ? "ES" : "US", 210, 183, 26, hi);
            } else if (sc === "winlock") {
                panel(140, 60, 140, 110, 1);
                text("Super", 210, 115, 28, p > 0.5 ? fg : hi, 1 - 0.65 * p);
                if (p > 0) { box(268, 40, 0, 0, bg, 0); lock(285, 70, 0.6, 1 - p, hi); }
            } else {
                bar(0); two();
                const r = 30 + 14 * Math.sin(p * Math.PI);
                dot(210, 122, r + 16, hi, 0.25 * p); dot(210, 122, r, hi, 1);
                text("⚡", 210, 123, 30, bg);
            }

            c.restore();
        }
    }
}
