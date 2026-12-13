import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kitemmodels as KItemModels
import org.kde.plasma.private.kicker as Kicker

// Loaded only while importing an application. Keep the private Kicker API here.
QQC2.Dialog {
    id: picker
    signal chosen(string label, string iconName, string command)

    title: i18n("Import Application")
    modal: true
    standardButtons: QQC2.Dialog.Cancel
    closePolicy: QQC2.Popup.CloseOnEscape
    anchors.centerIn: parent
    width: Math.min(Kirigami.Units.gridUnit * 28, parent.width - Kirigami.Units.largeSpacing * 2)
    height: Math.min(Kirigami.Units.gridUnit * 30, parent.height - Kirigami.Units.largeSpacing * 2)
    onOpened: searchField.forceActiveFocus()
    onClosed: picker.destroy()

    function decodeUrlPart(value) {
        try {
            return decodeURIComponent(value);
        } catch (error) {
            return value;
        }
    }

    function commandForApplication(favoriteId, entryUrl) {
        let desktopId = String(favoriteId || "");
        // Recent Plasma versions use applications: URLs instead of bare storage IDs.
        if (desktopId.startsWith("applications:"))
            desktopId = decodeUrlPart(desktopId.substring(13));
        desktopId = desktopId.split("/").pop();
        // A nested desktop entry may have a directory prefix in its storage ID.
        const fileName = decodeUrlPart(String(entryUrl || "").split("/").pop());
        if (fileName.endsWith(".desktop") && desktopId.endsWith("-" + fileName))
            desktopId = fileName;
        if (!desktopId.endsWith(".desktop") || desktopId.length <= 8)
            return "";
        const name = desktopId.slice(0, -8);
        // kstart takes the desktop name, without the .desktop suffix.
        if (/^[A-Za-z0-9_.][A-Za-z0-9_.-]*$/.test(name))
            return "kstart --application " + name;
        return "kstart --application='" + name.replace(/'/g, "'\\''") + "'";
    }

    Kicker.RootModel {
        id: apps
        flat: true
        sorted: true
        paginate: false
        appNameFormat: 0
        showAllApps: true
        showAllAppsCategorized: false
        showTopLevelItems: true
        showSeparators: false
        showRecentApps: false
        showRecentDocs: false
        showRecentFolders: false
        showPowerSession: false
    }

    contentItem: ColumnLayout {
        spacing: Kirigami.Units.smallSpacing

        QQC2.TextField {
            id: searchField
            Layout.fillWidth: true
            placeholderText: i18n("Search applications…")
            onTextEdited: applicationList.positionViewAtBeginning()
        }

        ListView {
            id: applicationList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: KItemModels.KSortFilterProxyModel {
                // With the other special categories disabled, All Applications is row 0.
                sourceModel: apps.count > 0 ? apps.modelForRow(0) : null
                filterRoleName: "display"
                filterString: searchField.text
                filterCaseSensitivity: Qt.CaseInsensitive
            }
            QQC2.ScrollBar.vertical: QQC2.ScrollBar {}

            delegate: QQC2.ItemDelegate {
                required property var model
                readonly property string appIcon: model.decoration || "application-x-executable"
                readonly property string launchCommand: picker.commandForApplication(model.favoriteId, model.url)
                width: applicationList.width - Kirigami.Units.smallSpacing
                text: model.display
                icon.name: appIcon.startsWith("/") ? "" : appIcon
                icon.source: appIcon.startsWith("/") ? "file://" + appIcon : ""
                enabled: launchCommand !== ""
                onClicked: {
                    picker.chosen(text, appIcon, launchCommand);
                    picker.accept();
                }
            }

            QQC2.Label {
                anchors.centerIn: parent
                visible: applicationList.count === 0
                text: i18n("No applications found")
            }
        }
    }
}
