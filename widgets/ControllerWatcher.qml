import QtQuick
import Quickshell
import Quickshell.Io

// ============================================================
//  Ryu Shell · Aviso de control conectado / desconectado (5.1)
//  Escucha los eventos del sistema (udev) y, cuando el control
//  se enciende o se apaga, envia una notificacion normal: sale
//  como globo y queda en el historial.
//  Solo avisa de dispositivos cuyo nombre contenga "x-box 360".
//  Lee las propiedades ACTION, DEVPATH y NAME de cada evento.
// ============================================================

Scope {
    id: root

    readonly property string filtro: "x-box 360"

    property string accion: ""
    property bool esEntrada: false

    function aviso(titulo, nombre) {
        Quickshell.execDetached(["notify-send", "-a", "Control", "-i", "input-gaming", titulo, nombre]);
    }

    function linea(texto) {
        if (texto.startsWith("ACTION=")) {
            root.accion = texto.substring(7);
        } else if (texto.startsWith("DEVPATH=")) {
            const ruta = texto.substring(8);
            const ultimo = ruta.substring(ruta.lastIndexOf("/") + 1);
            root.esEntrada = ultimo.startsWith("input");
        } else if (texto.startsWith("NAME=") && root.esEntrada) {
            const nombre = texto.substring(5).replace(/"/g, "");
            root.esEntrada = false;
            if (nombre.toLowerCase().indexOf(root.filtro) < 0) return;
            if (root.accion === "add") root.aviso("Control conectado", nombre);
            else if (root.accion === "remove") root.aviso("Control desconectado", nombre);
        }
    }

    Process {
        running: true
        command: ["setpriv", "--pdeathsig", "TERM", "stdbuf", "-oL", "udevadm", "monitor", "--udev", "--subsystem-match=input", "--property"]
        stdout: SplitParser {
            onRead: data => root.linea(data)
        }
    }
}
