import QtQuick
import qs.theme

// Campo de texto del panel de ajustes: nombre a la izquierda y caja con el texto
// (misma columna que SettingsDropdown).
// Teclado: una sola parada de Tab. Se escribe directo; Enter emite accepted(text);
// Escape emite escaped() (SettingsWindow decide a dónde va el foco).
// ▲ ▼ y Tab los maneja SettingsWindow; ◀ ▶ y Retroceso mueven el cursor y borran.
FocusScope {
    id: root

    property string title: ""
    property alias text: input.text
    property string placeholder: ""
    property int boxWidth: 380
    // Entra en la navegación por teclado del panel
    property bool kbNav: true
    signal accepted(string text)
    signal escaped()

    width: parent ? parent.width : 500
    implicitHeight: 34

    function clear() { input.text = ""; }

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
        color: Theme.alpha(Theme.primary, (input.activeFocus || boxHover.hovered) ? 0.16 : 0.06)
        border.width: 1
        border.color: Theme.alpha(Theme.primary, 0.4)

        HoverHandler { id: boxHover }

        RyuText {
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            visible: input.text === ""
            text: root.placeholder
            color: Theme.surfaceVariantText
            size: Theme.font.sm
        }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 14
            anchors.rightMargin: 14
            verticalAlignment: TextInput.AlignVCenter
            focus: true
            clip: true
            selectByMouse: true
            color: Theme.surfaceText
            selectionColor: Theme.alpha(Theme.primary, 0.4)
            selectedTextColor: Theme.surfaceText
            font.family: Theme.font.ui
            font.pixelSize: Theme.font.sm

            onAccepted: root.accepted(input.text)
            Keys.onEscapePressed: event => {
                root.escaped();
                event.accepted = true;
            }
        }

        // Anillo de foco (teclado)
        Rectangle {
            anchors.fill: parent
            anchors.margins: -4
            radius: Theme.radius.md + 3
            color: "transparent"
            border.width: 2
            border.color: Theme.surfaceText
            visible: input.activeFocus
        }
    }
}
