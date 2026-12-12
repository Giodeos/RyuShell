import QtQuick
import qs.theme
import qs.widgets

// Porcentaje con la barra de nivel de la shell.
// Teclado: una sola parada de Tab. ◀ ▶ bajan o suben el valor (keyStep puntos,
// se aplica al borrador de inmediato). ▲ ▼ y Tab los maneja SettingsWindow.
Item {
    id: root

    property string title: ""
    property int percent: 0
    property string valueText: ""     // si se indica, reemplaza el "N %"
    property int keyStep: 4           // cuánto cambia el valor con ◀ ▶
    // Entra en la navegación por teclado del panel
    property bool kbNav: true
    signal picked(int value)

    width: parent ? parent.width : 500
    implicitHeight: 34

    Keys.onLeftPressed: root.picked(Math.max(0, root.percent - root.keyStep))
    Keys.onRightPressed: root.picked(Math.min(100, root.percent + root.keyStep))

    RyuText {
        anchors.verticalCenter: parent.verticalCenter
        text: root.title
        color: Theme.surfaceText
        size: Theme.font.md
    }

    RyuLevelBar {
        id: bar
        x: 170
        width: root.width - x - 60
        anchors.verticalCenter: parent.verticalCenter
        value: root.percent / 100
        wheelEnabled: true
        onDragged: v => root.picked(Math.round(v * 100))
        onCommitted: v => {
            root.forceActiveFocus();
            root.picked(Math.round(v * 100));
        }
    }

    // Anillo de foco (teclado)
    Rectangle {
        anchors.fill: bar
        anchors.margins: -6
        radius: Theme.radius.md
        color: "transparent"
        border.width: 2
        border.color: Theme.surfaceText
        visible: root.activeFocus
    }

    RyuText {
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: root.valueText !== "" ? root.valueText : Math.round(bar.shownValue * 100) + " %"
        color: Theme.surfaceVariantText
        size: Theme.font.sm
    }
}
