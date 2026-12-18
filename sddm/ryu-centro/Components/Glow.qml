import QtQuick 2.15
import Qt5Compat.GraphicalEffects

RadialGradient {
    z: 1
    width: root.width * 0.42
    height: root.height * 0.9
    anchors.centerIn: parent
    gradient: Gradient {
        GradientStop { position: 0.0; color: "#C010192B" }
        GradientStop { position: 0.5; color: "#8C10192B" }
        GradientStop { position: 1.0; color: "#0010192B" }
    }
}
