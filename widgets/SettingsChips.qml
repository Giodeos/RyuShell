import QtQuick
import qs.theme

// Fila de opciones: nombre a la izquierda, botones a la derecha.
// Teclado (modo normal): una sola parada de Tab por fila. ◀ ▶ eligen la opción
// anterior o siguiente (se aplica al borrador de inmediato).
// Teclado (modo interruptor, enterToggles): cada botón es una parada de Tab.
// Tab, Shift+Tab y ◀ ▶ mueven el cursor entre botones sin aplicar nada;
// solo Enter o Espacio aplican el botón donde está el cursor.
// ▲ ▼ y Tab los maneja SettingsWindow.
Item {
    id: root

    property string title: ""
    property var options: []        // [{ id, label }]
    property string current: ""
    // Modo interruptor: solo Enter o Espacio aplican
    property bool enterToggles: false
    // Ancho total del grupo de botones (0 = cada botón mide lo de su texto)
    property int groupWidth: 0
    // Entra en la navegación por teclado del panel
    // (en modo interruptor entran los botones, no la fila)
    property bool kbNav: !root.enterToggles
    signal picked(string id)

    width: parent ? parent.width : 500
    implicitHeight: Math.max(34, flow.implicitHeight)

    // dir = -1 opción anterior, 1 opción siguiente (sin dar la vuelta)
    function step(dir) {
        const i = root.options.findIndex(o => o.id === root.current);
        const n = i < 0 ? 0 : Math.max(0, Math.min(root.options.length - 1, i + dir));
        if (n !== i && root.options[n]) root.picked(root.options[n].id);
    }

    // En modo interruptor las flechas las maneja el panel (mueven el cursor)
    Keys.onLeftPressed: event => {
        if (root.enterToggles) event.accepted = false;
        else root.step(-1);
    }
    Keys.onRightPressed: event => {
        if (root.enterToggles) event.accepted = false;
        else root.step(1);
    }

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

                // Modo interruptor: cada botón es una parada del teclado
                property bool kbNav: root.enterToggles

                width: root.groupWidth > 0 ? Math.floor((root.groupWidth - (root.options.length - 1) * Theme.spacing.sm) / root.options.length) : label.implicitWidth + 28
                height: 34
                radius: Theme.radius.md
                color: chip.active ? Theme.primary
                : Theme.alpha(Theme.primary, mouse.containsMouse ? 0.16 : 0.06)
                border.width: 1
                border.color: Theme.alpha(Theme.primary, 0.4)

                // Enter o Espacio aplican este botón (solo en modo interruptor)
                Keys.onReturnPressed: event => chip.press(event)
                Keys.onEnterPressed: event => chip.press(event)
                Keys.onSpacePressed: event => chip.press(event)

                function press(event) {
                    if (root.enterToggles) {
                        root.picked(chip.modelData.id);
                        event.accepted = true;
                    } else {
                        event.accepted = false;
                    }
                }

                RyuText {
                    id: label
                    anchors.centerIn: parent
                    text: chip.modelData.label
                    color: chip.active ? Theme.primaryText : Theme.surfaceText
                    size: Theme.font.sm
                }

                // Anillo de foco (teclado): en modo normal rodea la opción elegida;
                // en modo interruptor rodea el botón donde está el cursor
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: -4
                    radius: Theme.radius.md + 3
                    color: "transparent"
                    border.width: 2
                    border.color: Theme.surfaceText
                    visible: root.enterToggles ? chip.activeFocus : (root.activeFocus && chip.active)
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (root.enterToggles) chip.forceActiveFocus();
                        else root.forceActiveFocus();
                        root.picked(chip.modelData.id);
                    }
                }
            }
        }
    }
}
