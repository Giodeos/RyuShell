import QtQuick 2.15
import QtQuick.Controls 2.15
import Qt5Compat.GraphicalEffects

Item {
    id: welcome
    property string userName: ""
    property string faceIcon: ""
    property real size: root.height * 0.13

    Repeater {
        model: userModel
        delegate: Item {
            property bool mine: model.name === welcome.userName
            onMineChanged: if (mine) welcome.faceIcon = model.icon
            Component.onCompleted: if (mine) welcome.faceIcon = model.icon
        }
    }

    Column {
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.bottom: parent.bottom
        anchors.bottomMargin: root.height * 0.02
        spacing: root.height * 0.015

        Item {
            width: welcome.size
            height: welcome.size
            anchors.horizontalCenter: parent.horizontalCenter

            Image {
                id: face
                anchors.fill: parent
                visible: false
                fillMode: Image.PreserveAspectCrop
                sourceSize.width: 512
                sourceSize.height: 512
                source: welcome.faceIcon === "" ? "" : (welcome.faceIcon.indexOf("/") === 0 ? "file://" + welcome.faceIcon : welcome.faceIcon)
            }
            Rectangle {
                id: shape
                anchors.fill: parent
                radius: width / 2
                visible: false
            }
            OpacityMask {
                anchors.fill: parent
                source: face
                maskSource: shape
                visible: face.status === Image.Ready
            }
            Image {
                anchors.fill: parent
                source: Qt.resolvedUrl("../Assets/ryu-logo.png")
                fillMode: Image.PreserveAspectFit
                visible: face.status !== Image.Ready
            }
        }

        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: welcome.userName
            font.pixelSize: root.height * 0.024
            color: config.TimeTextColor
            renderType: Text.QtRendering
        }
    }
}
