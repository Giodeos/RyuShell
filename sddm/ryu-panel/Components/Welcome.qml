import QtQuick 2.15
import QtQuick.Controls 2.15

Item {
    id: welcome
    property string userName: ""

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 28 / 1440
        spacing: root.height * 0.035

        Image {
            id: logo
            opacity: 1
            anchors.horizontalCenter: parent.horizontalCenter
            height: root.height * 270 / 1440
            width: height
            source: Qt.resolvedUrl("../Assets/ryu-logo.png")
            fillMode: Image.PreserveAspectFit
            visible: status === Image.Ready
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: "Bienvenido, " + welcome.userName
            font.pixelSize: root.height * 0.026
            font.bold: true
            color: config.TimeTextColor
            renderType: Text.QtRendering
        }
    }
}
