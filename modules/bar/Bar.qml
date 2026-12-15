pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.modules.bar.components
import qs.modules.bar.popouts as BarPopouts
import qs.modules.bar.components.workspaces

RowLayout {
    id: root

    required property ShellScreen screen
    required property ScreenState screenState
    required property BarPopouts.Wrapper popouts
    required property bool fullscreen

    // La barra de abajo pasa su propia lista; la de arriba usa la de
    // shell.json, que es la que el usuario edita.
    property var entryList: null

    // A qué borde está pegada esta barra. Los popouts lo necesitan para salir
    // hacia dentro de la pantalla y no hacia fuera.
    property string edge: "top"
    readonly property int hPadding: Tokens.padding.large

    function closeTray(): void {
        if (!Config.bar.tray.compact)
            return;

        for (let i = 0; i < repeater.count; i++) {
            const tray = (repeater.itemAt(i) as EntryWrapper)?.item as Tray;
            if (tray)
                tray.expanded = false;
        }
    }

    function checkPopout(x: real): void {
        popouts.edge = root.edge;
        const ch = childAt(x, height / 2) as EntryWrapper;

        if (ch?.entryId !== "tray")
            closeTray();

        if (!ch) {
            popouts.hasCurrent = false;
            return;
        }

        const id = ch.entryId;
        const left = ch.x;

        if (id === "statusIcons" && Config.bar.popouts.statusIcons) {
            const items = (ch.item as StatusIcons).items;
            const icon = items.childAt(mapToItem(items, x, 0).x, items.height / 2);
            if (icon) {
                popouts.currentName = icon.name;
                popouts.currentCenter = Qt.binding(() => icon.mapToItem(root, icon.implicitWidth / 2, 0).x);
                popouts.hasCurrent = true;
            }
        } else if (id === "tray" && Config.bar.popouts.tray) {
            const tray = ch.item as Tray;
            if (!Config.bar.tray.compact || (tray.expanded && !tray.expandIcon.contains(mapToItem(tray.expandIcon, x, tray.implicitHeight / 2)))) {
                const index = Math.floor(((x - left - tray.padding * 2 + tray.spacing) / tray.layout.implicitWidth) * tray.items.count);
                const trayItem = tray.items.itemAt(index);
                if (trayItem) {
                    popouts.currentName = `traymenu${index}`;
                    popouts.currentCenter = Qt.binding(() => trayItem.mapToItem(root, trayItem.implicitWidth / 2, 0).x);
                    popouts.hasCurrent = true;
                } else {
                    popouts.hasCurrent = false;
                }
            } else {
                popouts.hasCurrent = false;
                tray.expanded = true;
            }
        } else if (["sysUsage", "agentUsage", "linkStatus", "nowPlaying", "weather", "notifCount", "recording", "awake"].includes(id)) {
            // Widgets propios: su popout se llama igual que la entrada, en
            // minúsculas, y se centra sobre el propio widget.
            const names = {
                awake: "awake",
                sysUsage: "sysusage",
                agentUsage: "agentusage",
                linkStatus: "linkstatus",
                nowPlaying: "nowplaying",
                weather: "weatherchip",
                notifCount: "notifcount",
                recording: "recordingchip"
            };
            popouts.currentName = names[id];
            popouts.currentCenter = Qt.binding(() => ch.mapToItem(root, ch.width / 2, 0).x);
            popouts.hasCurrent = true;
        } else if (id === "activeWindow" && Config.bar.popouts.activeWindow && Config.bar.activeWindow.showOnHover) {
            popouts.currentName = id.toLowerCase();
            popouts.currentCenter = (ch.item as Item).mapToItem(root, (ch.item as Item).implicitWidth / 2, 0).x ?? 0;
            popouts.hasCurrent = true;
        }
    }

    function handleWheel(x: real, angleDelta: point): void {
        const ch = childAt(x, height / 2) as EntryWrapper;
        if (ch?.entryId === "workspaces" && Config.bar.scrollActions.workspaces) {
            // Workspace scroll
            const mon = Hypr.monitorFor(screen);
            if (!mon || angleDelta.y === 0)
                return;

            const specialWs = Hypr.specialWorkspaceFor(mon)?.address;
            if (specialWs)
                Hypr.toggleSpecial(specialWs);
            else if (mon.activeWorkspace && (angleDelta.y < 0 || mon.activeWorkspace.address !== "1"))
                Hypr.focusWorkspace(`r${angleDelta.y > 0 ? "-" : "+"}1`);
        } else if (x < screen.width / 2 && Config.bar.scrollActions.volume) {
            // Volume scroll on left half
            if (angleDelta.y > 0)
                Audio.incrementVolume();
            else if (angleDelta.y < 0)
                Audio.decrementVolume();
        } else if (Config.bar.scrollActions.brightness) {
            // Brightness scroll on right half
            const monitor = Brightness.getMonitorForScreen(screen);
            if (angleDelta.y > 0)
                monitor.setBrightness(monitor.brightness + GlobalConfig.services.brightnessIncrement);
            else if (angleDelta.y < 0)
                monitor.setBrightness(monitor.brightness - GlobalConfig.services.brightnessIncrement);
        }
    }

    spacing: Tokens.spacing.medium

    Repeater {
        id: repeater

        model: ScriptModel {
            values: root.entryList ?? root.Config.bar.entries.values.filter(e => e.enabled)
        }

        DelegateChooser {
            role: "id"

            DelegateChoice {
                roleValue: "spacer"
                delegate: EntryWrapper {
                    // Barra horizontal: lo que reparte el hueco es el ancho.
                    // Con fillHeight (lo correcto en la barra vertical de
                    // upstream) el espaciador no empujaba nada.
                    Layout.fillWidth: true
                }
            }
            DelegateChoice {
                roleValue: "logo"
                delegate: EntryWrapper {
                    OsIcon {
                        objectName: "taskbarLogo"
                    }
                }
            }
            DelegateChoice {
                roleValue: "workspaces"
                delegate: EntryWrapper {
                    Workspaces {
                        objectName: "taskbarWorkspaces"
                        screen: root.screen
                        fullscreen: root.fullscreen
                    }
                }
            }
            DelegateChoice {
                roleValue: "activeWindow"
                delegate: EntryWrapper {
                    ActiveWindow {
                        objectName: "taskbarActiveWindow"
                        bar: root
                        monitor: Brightness.getMonitorForScreen(root.screen)
                    }
                }
            }
            DelegateChoice {
                roleValue: "tray"
                delegate: EntryWrapper {
                    Tray {
                        objectName: "taskbarTray"
                    }
                }
            }
            DelegateChoice {
                roleValue: "clock"
                delegate: EntryWrapper {
                    Clock {
                        objectName: "taskbarClock"
                    }
                }
            }
            // Añadido local: chips de target / IPs / puertos a la escucha.
            // Se activa poniendo "pentest" entre los entries de la barra en
            // ~/.config/caelestia/shell.json
            DelegateChoice {
                roleValue: "pentest"
                delegate: EntryWrapper {
                    PentestStatus {
                        objectName: "taskbarPentest"
                        bar: root
                    }
                }
            }
            // Añadidos locales. Se activan poniendo su id entre los entries de
            // la barra en ~/.config/caelestia/shell.json.
            DelegateChoice {
                roleValue: "sysUsage"
                delegate: EntryWrapper {
                    SysUsage {
                        objectName: "taskbarSysUsage"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "agentUsage"
                delegate: EntryWrapper {
                    AgentUsage {
                        objectName: "taskbarAgentUsage"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "linkStatus"
                delegate: EntryWrapper {
                    LinkStatus {
                        objectName: "taskbarLinkStatus"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "nowPlaying"
                delegate: EntryWrapper {
                    NowPlaying {
                        objectName: "taskbarNowPlaying"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "weather"
                delegate: EntryWrapper {
                    WeatherChip {
                        objectName: "taskbarWeatherChip"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "notifCount"
                delegate: EntryWrapper {
                    NotifCount {
                        objectName: "taskbarNotifCount"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "recording"
                delegate: EntryWrapper {
                    RecordingChip {
                        objectName: "taskbarRecordingChip"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "audioViz"
                delegate: EntryWrapper {
                    AudioViz {
                        objectName: "taskbarAudioViz"
                    }
                }
            }
            DelegateChoice {
                roleValue: "awake"
                delegate: EntryWrapper {
                    AwakeStatus {
                        objectName: "taskbarAwake"
                        screenState: root.screenState
                    }
                }
            }
            DelegateChoice {
                roleValue: "statusIcons"
                delegate: EntryWrapper {
                    StatusIcons {
                        objectName: "taskbarStatusIcons"
                    }
                }
            }
            DelegateChoice {
                roleValue: "power"
                delegate: EntryWrapper {
                    Power {
                        objectName: "taskbarPowerButton"
                        screenState: root.screenState
                    }
                }
            }
        }
    }

    component EntryWrapper: Item {
        required property var modelData
        required property int index
        default property Item item
        readonly property string entryId: modelData.id

        Layout.leftMargin: index === 0 ? root.hPadding : 0
        Layout.rightMargin: index === repeater.count - 1 ? root.hPadding : 0
        Layout.alignment: Qt.AlignVCenter

        implicitWidth: item?.implicitWidth ?? 0
        implicitHeight: item?.implicitHeight ?? 0

        children: item
    }
}
