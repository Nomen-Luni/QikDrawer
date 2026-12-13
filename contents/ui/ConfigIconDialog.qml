import QtQuick
import org.kde.iconthemes as KIconThemes

KIconThemes.IconDialog {
    property var onChosen: null
    onIconNameChanged: {
        if (iconName && onChosen) {
            onChosen(iconName);
        }
    }
}
