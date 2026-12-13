import QtQuick
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.plasma.plasma5support as Plasma5Support
import "CardUtils.js" as CardUtils

PlasmoidItem {
    id: root

    readonly property color separatorColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)
    readonly property color cardBorderColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.12)

    readonly property var widgetConfig: Plasmoid.configuration

    preferredRepresentation: compactRepresentation
    preloadFullRepresentation: true

    // List of card objects: [{ title: "...", icon: "...", command: "..." }]
    property var cardsList: []

    // Data source for executing bash commands
    Plasma5Support.DataSource {
        id: executable
        engine: "executable"
        connectedSources: []

        onNewData: function(sourceName, data) {
            if (data && data["exit code"] !== undefined && data["exit code"] !== 0) {
                console.warn("QikDrawer: command exited with code", data["exit code"], data["stderr"] || "");
            }
            disconnectSource(sourceName);
        }
    }

    // Timer for delayed command launch (300 ms) so the popup finishes closing and deactivating
    Timer {
        id: delayedCommandTimer
        interval: 300
        repeat: false
        property string commandToRun: ""

        onTriggered: {
            if (commandToRun && commandToRun.trim() !== "") {
                root.runCommand(commandToRun);
                commandToRun = "";
            }
        }
    }

    function shellQuote(str) {
        return "'" + str.replace(/'/g, "'\\''") + "'";
    }

    function runCommand(cmd) {
        if (!cmd || cmd.trim() === "") {
            return;
        }
        // Detach in a new session via bash so quotes, shell syntax, GUI apps, and D-Bus widget triggers work cleanly
        var wrapped = "setsid -f bash -c " + shellQuote(cmd.trim()) + " </dev/null >/dev/null 2>&1";
        executable.disconnectSource(wrapped);
        executable.connectSource(wrapped);
    }

    function runCommandDelayed(cmd) {
        delayedCommandTimer.commandToRun = cmd;
        delayedCommandTimer.restart();
    }

    function loadCards() {
        try {
            var raw = Plasmoid.configuration ? Plasmoid.configuration.cardsJson : "";
            cardsList = CardUtils.parseCards(raw);
        } catch (err) {
            console.error("QikDrawer: error parsing cards JSON:", err);
            cardsList = [];
        }
    }

    Connections {
        target: Plasmoid.configuration
        function onCardsJsonChanged() {
            root.loadCards();
        }
    }

    Component.onCompleted: {
        loadCards();
    }

    // ==========================================
    // Compact Representation (Panel Button)
    // ==========================================
    compactRepresentation: PanelButton { launcher: root }

    // ==========================================
    // Full Representation (Dropdown Popup Window)
    // ==========================================
    fullRepresentation: LauncherPopup { launcher: root }

}
