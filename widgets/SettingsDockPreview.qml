import QtQuick
import Quickshell
import qs.theme
import qs.services

// Simulacion del dock (4.18) en la seccion Dock de Ajustes.
// Fondo y barra con el diseño elegido, dos ventanas de muestra en mosaico y el dock
// alineado con sus marcos, igual que el dock real. Muestra lo elegido aunque no se haya aplicado.
// Pasa el mouse sobre el dock para probar la ampliacion.
Item {
    id: root

    property real virtualWidth: 1280

    readonly property string pos: SettingsPanel.dockPosition
    readonly property bool horiz: pos === "top" || pos === "bottom"
    readonly property real icon: SettingsPanel.dockIconSize
    readonly property real cell: icon + 8
    readonly property real pad: SettingsPanel.dockPadding
    readonly property real maxMag: SettingsPanel.dockMagnify / 100
    readonly property var names: ["folder", "utilities-terminal", "internet-web-browser", "multimedia-audio-player", "preferences-system"]
    readonly property int count: names.length + (SettingsPanel.dockSettingsButton ? 1 : 0)
    property real cursor: -1

    // Separacion de las ventanas respecto al area que reserva la barra (igual que el dock real)
    readonly property int gapWin: 10
    readonly property bool floating: SettingsPanel.design !== "ryuketsu"
    function insetFor(edge) {
        var on = SettingsPanel.position === edge;
        if (root.floating) return on ? SettingsPanel.barGap + SettingsPanel.barHeight : 0;
        return on ? SettingsPanel.barHeight : SettingsPanel.frameThickness;
    }
    // Marcos de las ventanas
    readonly property real aL: insetFor("left") + gapWin
    readonly property real aT: insetFor("top") + gapWin
    readonly property real aR: insetFor("right") + gapWin
    readonly property real aB: insetFor("bottom") + gapWin

    clip: true

    // Fondo actual y barra con el diseño y la posicion elegidos
    SettingsPreview {
        anchors.fill: parent
        virtualWidth: root.virtualWidth
        design: SettingsPanel.design
        position: SettingsPanel.position
    }

    Item {
        id: screen
        width: root.virtualWidth
        height: Math.round(root.virtualWidth * 9 / 16)
        scale: root.width / root.virtualWidth
        transformOrigin: Item.TopLeft

        // Dos ventanas de muestra en mosaico
        Repeater {
            model: 2
            Rectangle {
                required property int index
                readonly property real w: (screen.width - root.aL - root.aR - root.gapWin) / 2
                x: root.aL + index * (w + root.gapWin)
                y: root.aT
                width: w
                height: screen.height - root.aT - root.aB
                radius: 8
                color: Theme.alpha(Theme.surfaceContainerHigh, 0.88)
                border.width: 1
                border.color: Theme.alpha(Theme.outline, 0.7)

                Rectangle {
                    width: parent.width
                    height: 24
                    radius: 8
                    color: Theme.alpha(Theme.primary, 0.14)
                }
            }
        }

        Rectangle {
            id: box
            visible: SettingsPanel.dockShow
            width: Math.ceil(grid.implicitWidth + (root.horiz ? root.pad * 2 : 8))
            height: Math.ceil(grid.implicitHeight + (root.horiz ? 0 : root.pad * 2))
            radius: 14
            color: SettingsPanel.dockShowBackground ? Theme.panelBackground : "transparent"
            border.width: SettingsPanel.dockShowBorder ? 2 : 0
            border.color: Theme.primary

            // Su borde: misma distancia que las ventanas. A lo largo: alineado con sus marcos.
            readonly property real off: (root.horiz ? (root.pos === "top" ? root.aT : root.aB) : (root.pos === "left" ? root.aL : root.aR)) + SettingsPanel.dockMargin
            readonly property string al: SettingsPanel.dockAlignmentEff
            readonly property real alongX: al === "end" ? screen.width - width - root.aR : (al === "center" ? root.aL + (screen.width - root.aL - root.aR - width) / 2 : root.aL)
            readonly property real alongY: al === "end" ? screen.height - height - root.aB : (al === "center" ? root.aT + (screen.height - root.aT - root.aB - height) / 2 : root.aT)
            x: root.horiz ? alongX : (root.pos === "left" ? off : screen.width - width - off)
            y: root.horiz ? (root.pos === "top" ? off : screen.height - height - off) : alongY
            Behavior on x { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
            Behavior on y { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

            MouseArea {
                anchors.fill: parent
                hoverEnabled: true
                onPositionChanged: m => root.cursor = root.horiz ? m.x : m.y
                onExited: root.cursor = -1
            }

            Grid {
                id: grid
                anchors.centerIn: parent
                columns: root.horiz ? root.count : 1
                spacing: SettingsPanel.dockItemSpacing
                horizontalItemAlignment: Grid.AlignHCenter
                verticalItemAlignment: Grid.AlignVCenter

                Repeater {
                    model: root.count

                    Item {
                        id: it
                        required property int index
                        readonly property bool isLogo: index === root.names.length
                        width: root.horiz ? root.cell : root.cell + root.pad * 2
                        height: root.horiz ? root.cell + root.pad * 2 : root.cell

                        readonly property real mag: {
                            if (root.cursor < 0) return 1.0;
                            var c = it.mapToItem(box, it.width / 2, it.height / 2);
                            var p = root.horiz ? c.x : c.y;
                            var dist = Math.abs(root.cursor - p);
                            var r = root.cell * 2.0;
                            if (dist >= r) return 1.0;
                            return 1.0 + (root.maxMag - 1.0) * 0.5 * (1 + Math.cos(Math.PI * dist / r));
                        }

                        Item {
                            anchors.centerIn: parent
                            width: root.cell
                            height: root.cell
                            scale: it.mag
                            Behavior on scale { NumberAnimation { duration: 90; easing.type: Easing.OutQuad } }

                            Image {
                                anchors.centerIn: parent
                                width: root.icon
                                height: root.icon
                                source: it.isLogo ? "file://" + Quickshell.shellDir + "/assets/logo/ryu-logo.png" : "image://icon/" + root.names[it.index]
                                sourceSize.width: root.icon * 2
                                sourceSize.height: root.icon * 2
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                            }

                            // Indicador de app abierta (1ra y 3ra de la muestra)
                            Rectangle {
                                readonly property bool isLine: SettingsPanel.dockIndicator === "line"
                                readonly property real longSide: isLine ? root.icon * 0.6 : 5
                                readonly property real shortSide: isLine ? 2 : 5
                                visible: !it.isLogo && (it.index === 0 || it.index === 2)
                                color: Theme.primary
                                radius: shortSide / 2
                                width: root.horiz ? longSide : shortSide
                                height: root.horiz ? shortSide : longSide
                                x: root.horiz ? (root.cell - width) / 2 : (root.pos === "left" ? 0 : root.cell - width)
                                y: root.horiz ? (root.pos === "top" ? 0 : root.cell - height) : (root.cell - height) / 2
                            }
                        }
                    }
                }
            }
        }
    }
}
