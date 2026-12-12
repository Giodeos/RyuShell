import QtQuick
import qs.theme

// Botón del panel de ajustes (pie, secciones y aviso).
// Teclado: lo recorre SettingsWindow (Tab y flechas); Enter o Espacio pulsan.
Rectangle {
    id: root

    property string label: ""
    property bool primary: false
    // Marcado desde afuera (aviso «Hay cambios sin aplicar»): muestra el mismo anillo
    property bool marked: false
    // Entra en la navegación por teclado del panel
    property bool kbNav: true
    signal clicked()

    width: text.implicitWidth + 36
    height: 36
    radius: Theme.radius.md
    opacity: root.enabled ? 1 : 0.4
    color: root.primary ? Theme.primary : Theme.alpha(Theme.primary, mouse.containsMouse && root.enabled ? 0.18 : 0.06)
    border.width: 1
    border.color: Theme.alpha(Theme.primary, 0.4)

    Keys.onReturnPressed: root.clicked()
    Keys.onEnterPressed: root.clicked()
    Keys.onSpacePressed: root.clicked()

    RyuText {
        id: text
        anchors.centerIn: parent
        text: root.label
        color: root.primary ? Theme.primaryText : Theme.surfaceText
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
        visible: root.activeFocus || root.marked
    }

    MouseArea {
        id: mouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}
