import QtQuick
import qs.theme

// Lista desplegable: nombre a la izquierda y caja con la opcion elegida.
// Al pulsar se abre la lista debajo (sin ventana aparte); elegir cierra la lista.
// options: [{ id, label, font }]  (font es opcional: muestra el nombre con esa tipografia)
// Teclado: una sola parada de Tab. Enter o Espacio abren la lista; con la lista
// abierta ▲ ▼ eligen, Enter confirma y Escape cierra solo la lista.
// Con la lista cerrada, ▲ ▼ y Tab los maneja SettingsWindow.
Item {
    id: root

    property string title: ""
    property var options: []
    property string current: ""
    property bool open: false
    property int boxWidth: 260
    // Fila resaltada con el teclado mientras la lista está abierta
    property int hi: 0
    // Entra en la navegación por teclado del panel
    property bool kbNav: true
    signal picked(string id)

    readonly property var currentOption: root.options.find(o => o.id === root.current) ?? null

    width: parent ? parent.width : 500
    implicitHeight: box.height + (root.open ? list.height + Theme.spacing.xs : 0)

    function openList() {
        const i = root.options.findIndex(o => o.id === root.current);
        root.hi = Math.max(0, i);
        root.open = true;
    }

    function choose(i) {
        if (i < 0 || i >= root.options.length) return;
        root.open = false;
        root.picked(root.options[i].id);
    }

    // Si el foco se va a otro control, la lista se cierra
    onActiveFocusChanged: { if (!root.activeFocus) root.open = false; }

    Keys.onPressed: event => {
        const k = event.key;
        const confirm = k === Qt.Key_Return || k === Qt.Key_Enter || k === Qt.Key_Space;

        if (!root.open) {
            if (confirm) {
                root.openList();
                event.accepted = true;
            }
            return;
        }

        if (k === Qt.Key_Up) {
            root.hi = Math.max(0, root.hi - 1);
            event.accepted = true;
        } else if (k === Qt.Key_Down) {
            root.hi = Math.min(root.options.length - 1, root.hi + 1);
            event.accepted = true;
        } else if (confirm) {
            root.choose(root.hi);
            event.accepted = true;
        } else if (k === Qt.Key_Escape) {
            root.open = false;
            event.accepted = true;
        } else if (k === Qt.Key_Left || k === Qt.Key_Right) {
            event.accepted = true;
        } else if (k === Qt.Key_Tab || k === Qt.Key_Backtab || k === Qt.Key_Backspace) {
            // Cierra la lista y deja que SettingsWindow mueva el foco
            root.open = false;
        }
    }

    RyuText {
        y: 7
        text: root.title
        color: Theme.surfaceText
        size: Theme.font.md
    }

    Rectangle {
        id: box
        x: 170
        width: root.boxWidth
        height: 34
        radius: Theme.radius.md
        color: Theme.alpha(Theme.primary, (boxMouse.containsMouse || root.open) ? 0.16 : 0.06)
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.4)

        RyuText {
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.currentOption ? root.currentOption.label : ""
            color: Theme.surfaceText
            size: Theme.font.sm
            font.family: (root.currentOption && root.currentOption.font) ? root.currentOption.font : Theme.font.ui
        }

        RyuText {
            anchors.right: parent.right
            anchors.rightMargin: 14
            anchors.verticalCenter: parent.verticalCenter
            text: root.open ? "▴" : "▾"
            color: Theme.primary
            size: Theme.font.sm
        }

        // Anillo de foco (teclado)
        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            radius: Theme.radius.md + 3
            color: "transparent"
            border.width: 2
            border.color: Theme.surfaceText
            visible: root.activeFocus && !root.open
        }

        MouseArea {
            id: boxMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.forceActiveFocus();
                if (root.open) root.open = false;
                else root.openList();
            }
        }
    }

    Rectangle {
        id: list
        visible: root.open
        x: 170
        y: box.height + Theme.spacing.xs
        width: root.boxWidth
        height: col.height + 8
        radius: Theme.radius.md
        color: Theme.surfaceContainerHigh
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.4)

        Column {
            id: col
            x: 4
            y: 4
            width: parent.width - 8

            Repeater {
                model: root.options

                Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    readonly property bool active: root.current === row.modelData.id
                    readonly property bool marked: root.open && root.hi === row.index

                    width: col.width
                    height: 32
                    radius: Theme.radius.md
                    color: row.marked ? Theme.alpha(Theme.primary, 0.3)
                    : (row.active ? Theme.alpha(Theme.primary, 0.22)
                    : Theme.alpha(Theme.primary, rowMouse.containsMouse ? 0.1 : 0))

                    RyuText {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: row.modelData.label
                        color: row.active ? Theme.primary : Theme.surfaceText
                        size: Theme.font.sm
                        font.family: row.modelData.font ?? Theme.font.ui
                    }

                    // Marca del teclado (fila resaltada)
                    Rectangle {
                        anchors.fill: parent
                        radius: Theme.radius.md
                        color: "transparent"
                        border.width: 2
                        border.color: Theme.surfaceText
                        visible: row.marked && root.activeFocus
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.forceActiveFocus();
                            root.choose(row.index);
                        }
                    }
                }
            }
        }
    }
}
