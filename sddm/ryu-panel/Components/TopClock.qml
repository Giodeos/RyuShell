import QtQuick 2.15
import QtQuick.Controls 2.15

Column {
    id: topClock
    anchors.top: parent.top
    anchors.right: parent.right
    anchors.topMargin: root.height * 0.04
    anchors.rightMargin: root.width * 0.03
    spacing: -root.height * 0.018
    z: 2

    Label {
        id: timeLabel
        font.pixelSize: root.height * 0.075
        font.bold: true
        color: config.TimeTextColor
        renderType: Text.QtRendering
        function updateTime() {
            text = new Date().toLocaleTimeString(Qt.locale(config.Locale), config.HourFormat !== "" ? config.HourFormat : Locale.ShortFormat)
        }
    }

    Label {
        id: dateLabel
        width: timeLabel.implicitWidth * 0.94
        x: (timeLabel.implicitWidth - width) / 2
        height: root.height * 0.04
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        font.pixelSize: root.height * 0.026
        fontSizeMode: Text.Fit
        minimumPixelSize: 10
        color: config.DateTextColor
        renderType: Text.QtRendering
        function updateTime() {
            text = new Date().toLocaleDateString(Qt.locale(config.Locale), "dddd, d MMMM yyyy")
        }
    }

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: {
            dateLabel.updateTime()
            timeLabel.updateTime()
        }
    }

    Component.onCompleted: {
        dateLabel.updateTime()
        timeLabel.updateTime()
    }
}
