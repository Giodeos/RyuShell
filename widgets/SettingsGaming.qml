import QtQuick
import qs.theme
import qs.services

// ============================================================
//  Sección Modo Gaming (4.21b)
//  Todo se guarda al instante: no usa borrador ni Aplicar.
// ============================================================
Column {
    id: root

    width: 560
    spacing: Theme.spacing.lg

    // Al abrir la sección se revisa qué lanzadores hay instalados
    onVisibleChanged: {
        if (visible)
            GameSettings.refresh();
    }

    readonly property var launchers: [
        { id: "steam", label: "Steam" },
        { id: "heroic", label: "Heroic" },
        { id: "heronite", label: "Heronite" }
    ]
    readonly property var ids: Object.keys(GameSettings.controllers)

    // ---------- Lanzador ----------
    RyuText {
        text: "Lanzador por defecto"
        color: Theme.surfaceText
        size: Theme.font.lg
        weight: Theme.font.bold
    }

    Repeater {
        model: root.launchers

        Item {
            id: row
            required property var modelData
            readonly property bool installed: GameSettings.isInstalled(row.modelData.id)

            width: root.width
            height: 34

            RyuText {
                anchors.verticalCenter: parent.verticalCenter
                text: row.modelData.label + (row.installed ? "" : " (no instalado)")
                color: row.installed ? Theme.surfaceText : Theme.surfaceVariantText
                size: Theme.font.md
            }

            RyuSwitch {
                x: 170
                anchors.verticalCenter: parent.verticalCenter
                enabled: row.installed
                checked: row.installed && GameSettings.launcher === row.modelData.id
                // Solo uno encendido; apagar el encendido deja ninguno
                onToggled: GameSettings.setLauncher(checked ? "none" : row.modelData.id)
            }
        }
    }

    RyuText {
        width: parent.width
        wrapMode: Text.WordWrap
        text: "Se abre en modo consola al activar el Modo Gaming. Con todos apagados no se abre ninguno."
        color: Theme.surfaceVariantText
        size: Theme.font.sm
    }

    Item { width: 1; height: Theme.spacing.xs }

    // ---------- Espera ----------
    RyuText {
        text: "Al salir a mano"
        color: Theme.surfaceText
        size: Theme.font.lg
        weight: Theme.font.bold
    }

    SettingsChips {
        enterToggles: true
        title: "Espera (minutos)"
        groupWidth: 390
        options: GameSettings.waitOptions.map(m => ({ id: String(m), label: String(m) }))
        current: String(GameSettings.waitMinutes)
        onPicked: choice => GameSettings.setWait(Number(choice))
    }

    RyuText {
        width: parent.width
        wrapMode: Text.WordWrap
        text: "Si sales con Super+Ctrl+G, conectar el control no vuelve a activar el modo durante este tiempo."
        color: Theme.surfaceVariantText
        size: Theme.font.sm
    }

    Item { width: 1; height: Theme.spacing.xs }

    // ---------- Controles ----------
    RyuText {
        text: "Controles recordados"
        color: Theme.surfaceText
        size: Theme.font.lg
        weight: Theme.font.bold
    }

    RyuText {
        visible: root.ids.length === 0
        text: "Todavía no hay ninguno."
        color: Theme.surfaceVariantText
        size: Theme.font.sm
    }

    Repeater {
        model: root.ids

        Item {
            id: pad
            required property string modelData
            readonly property var info: GameSettings.controllers[pad.modelData] ?? ({})

            width: root.width
            height: 36

            RyuText {
                anchors.verticalCenter: parent.verticalCenter
                width: 340
                elide: Text.ElideRight
                text: pad.info.name ?? pad.modelData
                color: Theme.surfaceText
                size: Theme.font.md
            }

            RyuText {
                x: 360
                anchors.verticalCenter: parent.verticalCenter
                text: pad.info.use ? "Sí" : "No"
                color: Theme.surfaceVariantText
                size: Theme.font.md
            }

            SettingsButton {
                x: parent.width - width - 4
                anchors.verticalCenter: parent.verticalCenter
                label: "Olvidar"
                onClicked: GameSettings.forget(pad.modelData)
            }
        }
    }
}
