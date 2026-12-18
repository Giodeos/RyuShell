import QtQuick 2.15
import QtQuick.Layouts 1.15
import QtQuick.Controls 2.15
import QtQuick.Effects

RowLayout {
    id: btnRow

    property var shutdown: ["Shutdown", config.TranslateShutdown || textConstants.shutdown, sddm.canPowerOff]
    property var reboot: ["Reboot", config.TranslateReboot || textConstants.reboot, sddm.canReboot]
    property var suspend: ["Suspend", config.TranslateSuspend || textConstants.suspend, sddm.canSuspend]
    property var hibernate: ["Hibernate", config.TranslateHibernate || textConstants.hibernate, sddm.canHibernate]
    property ComboBox exposedSession

    property real iconSize: root.height * 0.024 + 2
    property real side: iconSize * 1.5
    property color accent: config.LoginButtonBackgroundColor

    Layout.alignment: Qt.AlignHCenter
    transform: Translate { y: -root.height * 324 / 1440 }
    Layout.bottomMargin: root.height * 0.11
    spacing: side * 0.6

    Repeater {
        id: systemButtons
        model: [shutdown, reboot, suspend, hibernate]

        RoundButton {
            id: b
            Layout.preferredWidth: btnRow.side
            Layout.preferredHeight: btnRow.side
            padding: 0
            text: modelData[1]
            hoverEnabled: true
            ToolTip.visible: hovered
            ToolTip.delay: 300
            ToolTip.text: text
            visible: config.HideSystemButtons != "true" && (config.BypassSystemButtonsChecks == "true" ? 1 : modelData[2])

            contentItem: Item {
                Image {
                    id: ico
                    anchors.centerIn: parent
                    width: btnRow.iconSize
                    height: btnRow.iconSize
                    sourceSize.width: btnRow.iconSize * 2
                    sourceSize.height: btnRow.iconSize * 2
                    source: Qt.resolvedUrl("../Assets/" + modelData[0] + ".svg")
                    visible: false
                }
                MultiEffect {
                    anchors.fill: ico
                    source: ico
                    brightness: 1.0
                    colorization: 1.0
                    colorizationColor: "#FFFFFF"
                }
            }

            background: Rectangle {
                radius: btnRow.side * 0.22
                color: Qt.rgba(btnRow.accent.r, btnRow.accent.g, btnRow.accent.b, b.hovered ? 0.9 : 0.6)
                border.width: 1.5
                border.color: "#FFFFFF"
            }

            Keys.onReturnPressed: clicked()
            onClicked: index == 0 ? sddm.powerOff() : index == 1 ? sddm.reboot() : index == 2 ? sddm.suspend() : sddm.hibernate()
        }
    }
}
