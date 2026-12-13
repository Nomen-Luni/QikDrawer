import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import "CardUtils.js" as CardUtils

KCM.SimpleKCM {
    id: configRoot

    property string cfg_cardsJson: Plasmoid.configuration ? Plasmoid.configuration.cardsJson : ""

    readonly property color separatorColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)

    ListModel {
        id: cardsListModel
    }

    property bool syncingCards: false
    property bool unsavedChanges: false

    onCfg_cardsJsonChanged: {
        if (!syncingCards && cfg_cardsJson)
            loadCardsFromConfig();
    }

    function serializeCardsModel() {
        let arr = [];
        for (let i = 0; i < cardsListModel.count; i++) {
            let item = cardsListModel.get(i);
            arr.push({
                title: item.title,
                icon: item.icon,
                command: item.command
            });
        }
        return JSON.stringify(arr);
    }

    function loadCardsFromConfig() {
        try {
            var raw = cfg_cardsJson || (Plasmoid.configuration ? Plasmoid.configuration.cardsJson : "");
            const parsed = CardUtils.parseCards(raw);
            cardsListModel.clear();
            for (let i = 0; i < parsed.length; i++) {
                cardsListModel.append(parsed[i]);
            }
        } catch (err) {
            console.error("QikDrawer Config: error parsing JSON:", err);
            cardsListModel.clear();
        }
    }

    function syncCardsToConfig() {
        syncingCards = true;
        try {
            cfg_cardsJson = serializeCardsModel();
        } finally {
            syncingCards = false;
        }
    }

    // Plasma calls this before saving the cfg_ properties.
    function saveConfig() {
        if (unsavedChanges) {
            syncCardsToConfig();
            unsavedChanges = false;
        }
    }

    function addCard() {
        cardsListModel.append({
            title: "WIDGET",
            icon: "application-x-executable",
            command: ""
        });
        unsavedChanges = true;
    }

    function removeCard(idx) {
        if (idx >= 0 && idx < cardsListModel.count) {
            cardsListModel.remove(idx, 1);
            unsavedChanges = true;
        }
    }

    function moveUp(idx) {
        if (idx > 0 && idx < cardsListModel.count) {
            cardsListModel.move(idx, idx - 1, 1);
            unsavedChanges = true;
        }
    }

    function moveDown(idx) {
        if (idx >= 0 && idx < cardsListModel.count - 1) {
            cardsListModel.move(idx, idx + 1, 1);
            unsavedChanges = true;
        }
    }

    function updateCardField(idx, field, value) {
        if (idx >= 0 && idx < cardsListModel.count) {
            cardsListModel.setProperty(idx, field, value);
            unsavedChanges = true;
        }
    }

    function importApplication(idx) {
        const component = Qt.createComponent(Qt.resolvedUrl("ApplicationPicker.qml"));
        if (component.status !== Component.Ready) {
            console.warn("QikDrawer: application picker unavailable:", component.errorString());
            importError.visible = true;
            return;
        }
        const picker = component.createObject(configRoot, {parent: QQC2.Overlay.overlay || configRoot});
        if (!picker) {
            importError.visible = true;
            return;
        }
        importError.visible = false;
        picker.chosen.connect(function(label, iconName, command) {
            if (idx >= 0 && idx < cardsListModel.count) {
                cardsListModel.set(idx, {title: label, icon: iconName, command: command});
                unsavedChanges = true;
            }
        });
        picker.open();
    }

    Component.onCompleted: {
        loadCardsFromConfig();
    }

    actions: [
        Kirigami.Action {
            id: cardCountAction
            text: i18np("%1 card configured", "%1 cards configured", cardsListModel.count)
            displayHint: Kirigami.DisplayHint.KeepVisible
            displayComponent: QQC2.Label {
                text: cardCountAction.text
                opacity: 0.7
            }
        },
        Kirigami.Action {
            icon.name: "list-add"
            text: i18n("Add Card")
            displayHint: Kirigami.DisplayHint.KeepVisible
            onTriggered: configRoot.addCard()
        }
    ]

    ConfigIconDialog { id: configIconDialog }
    ConfigFileDialog { id: configFileDialog }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.fillWidth: true

        Kirigami.InlineMessage {
            id: importError
            Layout.fillWidth: true
            visible: false
            type: Kirigami.MessageType.Error
            text: i18n("The application browser is unavailable. You can still edit launchers manually.")
        }

        // List of Cards
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing * 2

            Repeater {
                model: cardsListModel

                delegate: CardEditor {
                    editor: configRoot
                    cardCount: cardsListModel.count
                    iconDialog: configIconDialog
                    fileDialog: configFileDialog
                }
            }
        }
    }
}
