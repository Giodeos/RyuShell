import QtQuick
import qs.theme
import qs.services

// ============================================================
//  Sección Interruptores (4.20d)
//  Los tres actúan al instante: no usan borrador ni Aplicar.
// ============================================================
Column {
    id: root

    width: 560
    spacing: Theme.spacing.xl + Theme.spacing.sm

    // Al abrir la sección se lee el estado real de la luz nocturna
    onVisibleChanged: {
        if (visible)
            Switches.refreshNight();
    }
    Component.onCompleted: Switches.refreshNight()

    readonly property var onOff: [
        { id: "off", label: "Apagado" },
        { id: "on", label: "Encendido" }
    ]

    // ---------- Gamemode (Modo Gaming de la 4.21) ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.lg

        SettingsChips {
            enterToggles: true
            title: "Gamemode"
            options: root.onOff
            current: GamingMode.active ? "on" : "off"
            onPicked: choice => GamingMode.change(choice === "on")
        }

        RyuText {
            x: 170 + Theme.spacing.xs
            width: parent.width - x
            wrapMode: Text.WordWrap
            text: "Activa el Modo Gaming: rendimiento, sin avisos ni efectos. Igual que Super+Ctrl+G."
            color: Theme.surfaceVariantText
            size: Theme.font.sm
        }
    }

    // ---------- Fastfetch en el escritorio ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.lg

        SettingsChips {
            enterToggles: true
            title: "Fastfetch"
            options: root.onOff
            current: Switches.fetchOn ? "on" : "off"
            onPicked: choice => Switches.setFetch(choice === "on")
        }

        RyuText {
            x: 170 + Theme.spacing.xs
            width: parent.width - x
            wrapMode: Text.WordWrap
            text: "Abre una ventana con la información del sistema (ryufetch). Si la cierras tú, se apaga solo."
            color: Theme.surfaceVariantText
            size: Theme.font.sm
        }
    }

    // ---------- Luz nocturna ----------
    Column {
        width: parent.width
        spacing: Theme.spacing.lg

        SettingsChips {
            enterToggles: true
            title: "Luz nocturna"
            options: root.onOff
            current: Switches.nightOn ? "on" : "off"
            onPicked: choice => Switches.setNight(choice === "on")
        }

        RyuText {
            x: 170 + Theme.spacing.xs
            width: parent.width - x
            wrapMode: Text.WordWrap
            text: "Luz nocturna de KDE. La temperatura y el horario se ajustan en los ajustes de KDE."
            color: Theme.surfaceVariantText
            size: Theme.font.sm
        }
    }
}
