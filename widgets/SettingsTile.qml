import QtQuick
import qs.theme
import qs.widgets

// Miniatura que se puede elegir (diseño o posición de la barra).
// Teclado: solo la miniatura elegida de cada fila entra en el recorrido (una parada
// de Tab por fila). ◀ ▶ eligen la miniatura vecina de la misma fila (se aplica al
// borrador de inmediato). ▲ ▼ y Tab los maneja SettingsWindow.
Column {
    id: root

    property string label: ""
    property string design: "ryuketsu"
    property string position: "top"
    property bool active: false
    // Marca para encontrar las miniaturas hermanas de la fila
    readonly property bool isTile: true
    // Solo la miniatura elegida entra en la lista del teclado
    property bool kbNav: root.active
    signal picked()

    spacing: Theme.spacing.sm

    // Vecina de la misma fila: dir = -1 a la izquierda, 1 a la derecha
    function neighbor(dir) {
        const sibs = root.parent ? root.parent.children : [];
        const tiles = [];
        for (let i = 0; i < sibs.length; ++i) {
            if (sibs[i].isTile === true) tiles.push(sibs[i]);
        }
        const i = tiles.indexOf(root);
        const n = i + dir;
        return (i >= 0 && n >= 0 && n < tiles.length) ? tiles[n] : null;
    }

    function go(dir) {
        const n = root.neighbor(dir);
        if (!n) return;
        n.forceActiveFocus();
        n.picked();
    }

    Keys.onLeftPressed: root.go(-1)
    Keys.onRightPressed: root.go(1)
    Keys.onReturnPressed: root.picked()
    Keys.onEnterPressed: root.picked()
    Keys.onSpacePressed: root.picked()

    Rectangle {
        width: root.width
        height: Math.round((width - 8) * 9 / 16) + 8
        radius: Theme.radius.lg
        color: "transparent"
        border.width: root.active ? 3 : 1
        border.color: root.active || mouse.containsMouse ? Theme.primary : Theme.alpha(Theme.primary, 0.25)

        SettingsPreview {
            anchors.fill: parent
            anchors.margins: 4
            virtualWidth: 760
            design: root.design
            position: root.position
        }

        // Anillo de foco (teclado)
        Rectangle {
            anchors.fill: parent
            anchors.margins: -5
            radius: Theme.radius.lg + 4
            color: "transparent"
            border.width: 2
            border.color: Theme.surfaceText
            visible: root.activeFocus
        }

        MouseArea {
            id: mouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.forceActiveFocus();
                root.picked();
            }
        }
    }

    RyuText {
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.label
        color: root.active ? Theme.primary : Theme.surfaceText
        size: Theme.font.md
    }
}
