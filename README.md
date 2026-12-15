# QikDrawer

![QikDrawer.png](./preview.png)

A customisable, card-based quick-launch popup widget for KDE Plasma 6 allowing you to launch applications and custom Bash commands directly from the popup.

QikDrawer is based on [Widgeter](https://github.com/Akrentus/Widgeter), originally created by Akrentus. Many thanks to Akrentus for the original widget and for making its source code available.

QikDrawer extends the display configuration options of the original Widgeter, including:

- Custom popup titles and five titlebar display modes for each instance.
- Automatic popup width and height, with an optional manual card width.
- Standard and compact card heights, with icon-and-label, icon-only or label-only display modes.
- Configurable card and taskbar icon sizes, with a choice of taskbar emblems.

The Launchers settings page also supports importing an installed application into a card. The name, icon and launch command can still be edited manually. The browser uses Plasma's private Kicker application model, and imported commands use KDE's `kstart --application` utility. If the browser is unavailable on a particular Plasma version, manual card editing remains available.



## AI Usage Statement

QikDrawer was made using ChatGPT. Whilst design decisions (code as well as functionality) were made by a human, GPT implemented all the code changes.
The original base Widgeter code appears to be hand crafted.


## Installation

### Requirements

- KDE Plasma 6
- `kpackagetool6` (for command-line installation)
- `kstart` (for launching imported applications)

Developed and tested on KDE Plasma 6.7.5. Compatibility with earlier Plasma 6 versions has not been extensively tested.

### Method 1: From the KDE Story via Plasma

1. right-click your panel and select 'Add or Manage Widgets…'
2. Click 'Get New' in the Widgets page.
3. Select 'Donwnload New Widgets.'
4. Search for 'QikDrawer'
5. Click Install.
6. Click 'Add or Manage Widgets' and click on QikDrawer to add it to the panel.

### Method 2: Install from a .plasmoid package

1. Download a prepackaged `.plasmoid` file from [GitHub Releases](https://github.com/Nomen-Luni/QikDrawer/releases), if available, or create one from the repository folder:

   ```bash
   zip -r QikDrawer.plasmoid metadata.json contents/ LICENSE README.md
   ```

   Open System Settings or right-click your panel and select 'Add or Manage Widgets…'

2. Click 'Get New' in the Widgets page.

3. Select 'Install Widget from Local File...'

4. Select the .plasmoid file and confirm installation.

### Method 3: Install from the source directory

1. Open your terminal in the QikDrawer repository folder.

2. Install the widget using kpackagetool6:

   ```bash
   kpackagetool6 -t Plasma/Applet -i .
   ```

3. To update after modifying or pulling new changes:

   ```bash
   kpackagetool6 -t Plasma/Applet -u .
   ```

   If Plasma doesn’t reload the applet immediately, either log out and back in or restart Plasma Shell with:

   ```bash
   systemctl --user restart plasma-plasmashell.service
   ```


## Configuration

Right-click QikDrawer's panel icon and select **Configure QikDrawer…**. Each instance can be configured independently.

- **General:**

  - **Popup titlebar:** Choose between `Hidden`, `Empty`, `Icon and title`, `Icon only` or `Title only`. Hidden removes the titlebar and its separator; Empty retains both without displaying any content.

  - **Popup title:** Enter the text to display in the popup titlebar.

  - **Taskbar icon:** Select a system icon, choose a local image file, enter an icon name manually or reset to the default. This icon is also used in the popup titlebar when enabled.

  - **Taskbar icon size:** Choose `Small` or `Standard`.

  - **Taskbar emblem:** Choose `<none>`, `View-list`, `Favourite`, `Arrow`, `Chevron` or `Crossbars` to customise the icon overlay.

  - **Card display:** Choose `Icon and label`, `Icon only` or `Label only`.

  - **Card height:** Choose `Standard` or `Compact` (two-thirds of the standard height).

  - **Card width:** Set a preferred width in logical pixels, or enter `0` to size cards automatically to their content. In icon-only mode, card width follows card height.

  - **Card icon size:** Choose `Small` or `Standard`.

  - **Grid layout:** Arrange cards in `1 column` or `2 columns`.

- **Launchers:**

  - Select **Add Card** in the page header to create a launcher.

  - Select **Import Application…** on a card to search for an installed application and populate its label, icon and launch command automatically.

  - Edit each card's **Label**, **Icon** and **Command** as required, whether imported or configured manually.

  - Select an icon from the system icon theme or choose a local image file.

  - Use the up and down arrow buttons to change the card order, or the delete button to remove a card.

Select **Apply** or **OK** to save your changes.

## Uninstallation

### Method 1: Via GUI

1. Open **Add or Manage Widgets…**

2. Select the **Uninstallable** filter, locate QikDrawer and uninstall it.

### Method 2: Via commandline

Remove all QikDrawer instances from your panels or desktop, then run:

```bash
kpackagetool6 -t Plasma/Applet -r io.github.nomenluni.qikdrawer
```

## Authors

- Developed and maintained by **nomen luni**.

- Based on the original codebase of [Widgeter](https://github.com/Akrentus/Widgeter) by **Akrentus**.

## Source code

[GitHub repository](https://github.com/Nomen-Luni/QikDrawer)

## Licence

GPL-3.0-or-later.

A complete copy of the GPLv3 licence is included in [LICENSE](LICENSE).
