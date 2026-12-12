import QtQuick
import qs.theme

// Fila de opciones: nombre a la izquierda, botones a la derecha.
// Teclado: una sola parada de Tab por fila. ◀ ▶ eligen la opción anterior o
// siguiente (se aplica al borrador de inmediato). ▲ ▼ y Tab los maneja SettingsWindow.
Item {
    id: root

    property string title: ""
    property var options: []        // [{ id, label }]
    property string current: ""
    // Entra en la navegación por teclado del panel
    property bool kbNav: true
    signal picked(string id)

    width: parent ? parent.width : 500
    implicitHeight: Math.max(34, flow.implicitHeight)

    // dir = -1 opción anterior, 1 opción siguiente (sin dar la vuelta)
    function step(dir) {
        const i = root.options.findIndex(o => o.id === root.current);
        const n = i < 0 ? 0 : Math.max(0, Math.min(root.options.length - 1, i + dir));
        if (n !== i && root.options[n]) root.picked(root.options[n].id);
    }

    Keys.onLeftPressed: root.step(-1)
    Keys.onRightPressed: root.step(1)

    RyuText {
        y: 7
        text: root.title
        color: Theme.surfaceText
        size: Theme.font.md
    }

    Flow {
        id: flow
        x: 170
        width: root.width - x
        spacing: Theme.spacing.sm

        Repeater {
            model: root.options

            Rectangle {
                id: chip
                required property var modelData
                readonly property bool active: root.current === chip.modelData.id

                width: label.implicitWidth + 28
                height: 34
                radius: Theme.radius.md
                color: chip.active ? Theme.primary
                : Theme.alpha(Theme.primary, mouse.containsMouse ? 0.16 : 0.06)
                border.width: 1
                border.color: Theme.alpha(Theme.primary, 0.4)

                RyuText {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.active ? Theme.primaryText : Theme.surfaceText
                    size: Theme.font.sm
                }

                // Anillo de foco (teclado): rodea la opción elegida
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -4
                    radius: Theme.radius.md + 3
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.surfaceText
                    visible: root.activeFocus && chip.active
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        root.forceActiveFocus();
                        root.picked(chip.modelData.id);
                    }
                }
            }
        }
    }
}
