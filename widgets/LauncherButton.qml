import QtQuick
import qs.theme
import qs.services
import qs.widgets

// ============================================================
//  Ryu Shell · Botón del lanzador en la barra
//  Va antes de los escritorios. Su ícono cambia según el
//  estilo activo del lanzador.
//  Clic = abrir / cerrar el lanzador.
// ============================================================

Item {
    id: root

    readonly property bool vertical: Theme.barPosition === "left" || Theme.barPosition === "right"
    readonly property int box: Theme.size.systemIcon + 4
    readonly property int extraGap: 8        // separación extra con los escritorios

    width: root.box + (root.vertical ? 0 : root.extraGap)
    height: root.box + (root.vertical ? root.extraGap : 0)

    LauncherIcon {
        x: 1
        y: 1
        width: root.box - 2
        height: width
        style: Launcher.style
        color: Theme.primary
        scale: area.pressed ? 0.88 : (area.containsMouse ? 1.1 : 1.0)

        Behavior on scale {
            NumberAnimation { duration: Theme.anim.fast; easing.type: Theme.anim.easing }
        }
    }

    MouseArea {
        id: area
        width: root.box
        height: root.box
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: Launcher.toggle()
    }
}
