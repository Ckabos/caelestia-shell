import Quickshell

PersistentProperties {
    required property ShellScreen modelData

    // Drawer visibilities
    property bool bar
    property bool osd
    property bool session
    property bool launcher
    property bool dashboard
    property bool utilities
    property bool sidebar
    // Añadido local: generador de reverse shells. El IpcHandler de "drawers"
    // descubre los drawers iterando las propiedades bool de aquí, así que con
    // declararla ya responde a `drawers toggle revshells`.
    property bool revshells
    property bool reminders
    property bool speedtest
    property bool diskSpeedtest
    property bool wifiqr
    property bool agents
    property bool tailscale
    property bool dropbox
    property bool worldclock
    property bool keybinds
    property bool songrec
    property bool emojis
    property bool clipboard

    // Dashboard state
    property int dashboardTab
    property date dashboardDate: new Date()
}
