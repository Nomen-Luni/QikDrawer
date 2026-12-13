import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    id: configRoot

    property alias cfg_standardTaskbarIcon: taskbarIconField.standardSize
    property string cfg_taskbarEmblem: "crossbars"
    property alias cfg_standardCardIcons: cardIconSizeField.standardSize
    property string cfg_cardDisplay: "icon-and-label"
    property alias cfg_compactCards: heightField.compact
    property alias cfg_cardWidthOverride: cardWidthField.value
    property string cfg_popupTitlebar: "icon-and-title"
    property alias cfg_popupTitle: popupTitleField.text
    property string cfg_panelIcon: Plasmoid.configuration ? Plasmoid.configuration.panelIcon : "view-grid"
    property alias cfg_gridColumns: gridColumnsCombo.value

    property bool unsavedChanges: false

    function saveConfig() {
        unsavedChanges = false;
    }

    // Share the same badge-and-label layout between the menu and selected item.
    component EmblemLabel: RowLayout {
        id: emblemLabel
        required property string emblem
        required property string label
        spacing: Kirigami.Units.smallSpacing

        TaskbarEmblem {
            emblem: emblemLabel.emblem
            opacity: emblem === "none" ? 0 : 1
            Layout.alignment: Qt.AlignVCenter
        }
        QQC2.Label {
            text: emblemLabel.label
            textFormat: Text.PlainText
            Layout.fillWidth: true
            Layout.alignment: Qt.AlignVCenter
            elide: Text.ElideRight
        }
    }

    readonly property color separatorColor: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.15)

    ConfigIconDialog { id: configIconDialog }
    ConfigFileDialog { id: configFileDialog }

    ColumnLayout {
        spacing: Kirigami.Units.largeSpacing
        Layout.fillWidth: true

        ColumnLayout {
            Layout.fillWidth: true
            spacing: Kirigami.Units.smallSpacing

            Kirigami.Heading {
                level: 5
                text: i18n("Popup titlebar:")
                Layout.alignment: Qt.AlignLeft
            }

            QQC2.ComboBox {
                id: popupTitlebarField
                Layout.alignment: Qt.AlignLeft
                textRole: "label"
                valueRole: "value"
                model: [
                    { label: i18n("Hidden"), value: "hidden" },
                    { label: i18n("Empty"), value: "empty" },
                    { label: i18n("Icon and title"), value: "icon-and-title" },
                    { label: i18n("Icon only"), value: "icon-only" },
                    { label: i18n("Title only"), value: "title-only" }
                ]
                currentValue: configRoot.cfg_popupTitlebar
                onActivated: index => {
                    const selected = valueAt(index);
                    if (configRoot.cfg_popupTitlebar !== selected) {
                        configRoot.cfg_popupTitlebar = selected;
                        configRoot.unsavedChanges = true;
                    }
                }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Popup title:")
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
                Layout.alignment: Qt.AlignLeft
            }

            QQC2.TextField {
                id: popupTitleField
                Layout.fillWidth: true
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Taskbar icon:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            RowLayout {
                Layout.alignment: Qt.AlignLeft
                spacing: Kirigami.Units.smallSpacing

                Rectangle {
                    width: 36
                    height: 36
                    radius: 6
                    color: Qt.rgba(Kirigami.Theme.textColor.r, Kirigami.Theme.textColor.g, Kirigami.Theme.textColor.b, 0.08)
                    border.width: 1
                    border.color: configRoot.separatorColor

                    Kirigami.Icon {
                        anchors.centerIn: parent
                        width: 24
                        height: 24
                        source: configRoot.cfg_panelIcon || "view-grid"
                    }
                }

                QQC2.TextField {
                    id: panelIconField
                    text: configRoot.cfg_panelIcon
                    Layout.fillWidth: true
                    placeholderText: "view-grid"
                    onTextChanged: {
                        configRoot.cfg_panelIcon = text;
                    }
                }

                QQC2.Button {
                    icon.name: "preferences-desktop-icons"
                    text: i18n("System Icon…")
                    onClicked: {
                        configIconDialog.onChosen = function(name) {
                            configRoot.cfg_panelIcon = name;
                        };
                        configIconDialog.open();
                    }
                }

                QQC2.Button {
                    icon.name: "document-open"
                    text: i18n("Choose File…")
                    onClicked: {
                        configFileDialog.onChosen = function(path) {
                            configRoot.cfg_panelIcon = path;
                        };
                        configFileDialog.open();
                    }
                }

                QQC2.Button {
                    icon.name: "edit-clear"
                    text: i18n("Reset")
                    onClicked: {
                        configRoot.cfg_panelIcon = "view-grid";
                    }
                }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Taskbar icon size:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: taskbarIconField
                Layout.alignment: Qt.AlignLeft
                property bool standardSize: true
                model: [i18n("Small"), i18n("Standard")]
                currentIndex: standardSize ? 1 : 0
                onStandardSizeChanged: currentIndex = standardSize ? 1 : 0
                onActivated: index => { standardSize = index === 1 }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Taskbar emblem:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: taskbarEmblemField
                Layout.alignment: Qt.AlignLeft
                Layout.minimumWidth: Math.max(Kirigami.Units.gridUnit * 10, implicitWidth + Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing)
                Layout.minimumHeight: Kirigami.Units.iconSizes.small + topPadding + bottomPadding
                textRole: "label"
                valueRole: "value"
                model: [
                    { label: i18n("<none>"), value: "none" },
                    { label: i18n("View-list"), value: "view-list" },
                    { label: i18n("Favourite"), value: "favourite" },
                    { label: i18n("Arrow"), value: "arrow" },
                    { label: i18n("Chevron"), value: "chevron" },
                    { label: i18n("Crossbars"), value: "crossbars" }
                ]
                currentValue: configRoot.cfg_taskbarEmblem
                onActivated: index => {
                    const selected = valueAt(index);
                    if (configRoot.cfg_taskbarEmblem !== selected) {
                        configRoot.cfg_taskbarEmblem = selected;
                        configRoot.unsavedChanges = true;
                    }
                }

                // KDE paints displayText in the native background. Leave it blank
                // and overlay our preview while keeping the native arrow and popup.
                displayText: ""
                Accessible.name: currentText
                EmblemLabel {
                    parent: taskbarEmblemField
                    z: 1
                    anchors.fill: parent
                    anchors.leftMargin: taskbarEmblemField.leftPadding
                    anchors.rightMargin: taskbarEmblemField.rightPadding + Kirigami.Units.iconSizes.small + Kirigami.Units.smallSpacing
                    anchors.topMargin: taskbarEmblemField.topPadding
                    anchors.bottomMargin: taskbarEmblemField.bottomPadding
                    emblem: configRoot.cfg_taskbarEmblem
                    label: taskbarEmblemField.currentText
                }

                delegate: QQC2.MenuItem {
                    id: emblemItem
                    required property int index
                    text: taskbarEmblemField.textAt(index)
                    highlighted: taskbarEmblemField.highlightedIndex === index
                    contentItem: EmblemLabel {
                        emblem: taskbarEmblemField.valueAt(emblemItem.index)
                        label: emblemItem.text
                    }
                }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Card display:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: cardDisplayField
                Layout.alignment: Qt.AlignLeft
                textRole: "label"
                valueRole: "value"
                model: [
                    { label: i18n("Icon and label"), value: "icon-and-label" },
                    { label: i18n("Icon only"), value: "icon-only" },
                    { label: i18n("Label only"), value: "label-only" }
                ]
                currentValue: configRoot.cfg_cardDisplay
                onActivated: index => {
                    const selected = valueAt(index);
                    if (configRoot.cfg_cardDisplay !== selected) {
                        configRoot.cfg_cardDisplay = selected;
                        configRoot.unsavedChanges = true;
                    }
                }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Card height:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: heightField
                Layout.alignment: Qt.AlignLeft
                property bool compact: true
                model: [i18n("Standard"), i18n("Compact")]
                currentIndex: compact ? 1 : 0
                onCompactChanged: currentIndex = compact ? 1 : 0
                onActivated: index => { compact = index === 1 }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Card width: (0 = automatic)")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
                enabled: cardWidthField.enabled
            }

            QQC2.SpinBox {
                id: cardWidthField
                Layout.alignment: Qt.AlignLeft
                enabled: configRoot.cfg_cardDisplay !== "icon-only"
                from: 0
                to: 4096
                editable: true
                stepSize: 10
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Card icon size:")
                enabled: cardIconSizeField.enabled
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: cardIconSizeField
                enabled: configRoot.cfg_cardDisplay !== "label-only"
                Layout.alignment: Qt.AlignLeft
                property bool standardSize: true
                model: [i18n("Small"), i18n("Standard")]
                currentIndex: standardSize ? 1 : 0
                onStandardSizeChanged: currentIndex = standardSize ? 1 : 0
                onActivated: index => { standardSize = index === 1 }
            }

            Kirigami.Heading {
                level: 5
                text: i18n("Grid layout:")
                Layout.alignment: Qt.AlignLeft
                Layout.topMargin: Kirigami.Units.largeSpacing * 2
            }

            QQC2.ComboBox {
                id: gridColumnsCombo
                Layout.fillWidth: true
                property int value: (Plasmoid.configuration && Plasmoid.configuration.gridColumns) ? Plasmoid.configuration.gridColumns : 1

                model: [
                    i18n("1 column"),
                    i18n("2 columns")
                ]

                onValueChanged: {
                    let target = (value === 2 ? 1 : 0);
                    if (currentIndex !== target) {
                        currentIndex = target;
                    }
                }

                Component.onCompleted: {
                    let target = (value === 2 ? 1 : 0);
                    if (currentIndex !== target) {
                        currentIndex = target;
                    }
                }

                onActivated: index => {
                    value = (index === 1 ? 2 : 1);
                }

                onCurrentIndexChanged: {
                    let expected = (currentIndex === 1 ? 2 : 1);
                    if (value !== expected) {
                        value = expected;
                    }
                }
            }
        }
    }
}
