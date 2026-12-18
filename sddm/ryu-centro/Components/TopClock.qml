import QtQuick 2.15
import QtQuick.Controls 2.15

Label {
    id: info
    property date now: new Date()
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.topMargin: root.height * 0.022
    anchors.rightMargin: root.width * 0.01
    z: 2
    text: Qt.formatDateTime(now, "ddd dd MMM, HH.mm")
    color: config.TimeTextColor
    font.pixelSize: root.height * 0.0195
    renderType: Text.QtRendering

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: info.now = new Date()
    }
}
