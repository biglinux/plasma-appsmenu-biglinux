/*
    SPDX-FileCopyrightText: 2014 Sebastian Kügler <sebas@kde.org>
    SPDX-FileCopyrightText: 2020 Carl Schwan <carl@carlschwan.eu>
    SPDX-FileCopyrightText: 2021 Mikel Johnson <mikel5764@gmail.com>
    SPDX-FileCopyrightText: 2021 Noah Davis <noahadvs@gmail.com>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQml
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.plasma.components as PC3
import org.kde.plasma.extras as PlasmaExtras
import org.kde.kirigami as Kirigami
import org.kde.kirigamiaddons.components as KirigamiComponents
import org.kde.coreaddons as KCoreAddons
import org.kde.kcmutils as KCM
import org.kde.config as KConfig
import org.kde.plasma.plasmoid

PlasmaExtras.PlasmoidHeading {
    id: root

    // Alias to access the search text externally
    property alias searchText: searchField.text
    property Item configureButton: configureButton
    property Item avatar: avatar
    property real preferredNameAndIconWidth: 0

    contentHeight: Math.max(searchField.implicitHeight, configureButton.implicitHeight)

    leftPadding: 0
    rightPadding: 0
    topPadding: Math.round((background.margins.top - background.inset.top) / 2.0)
    bottomPadding: background.margins.bottom + Math.round((background.margins.bottom - background.inset.bottom) / 2.0)

    KCoreAddons.KUser {
        id: kuser
    }

    spacing: kickoff.backgroundMetrics.spacing

    // BigLinux: typing while the focus is elsewhere in the header searches.
    // Kickoff sets this on a layout that this header does not have.
    Keys.forwardTo: searchField.activeFocus ? null : searchField

    function tabSetFocus(event, invertedTarget, normalTarget) {
        const reason = event.key === Qt.Key_Tab ? Qt.TabFocusReason : Qt.BacktabFocusReason
        if (kickoff.paneSwap) {
            invertedTarget.forceActiveFocus(reason)
        } else if (normalTarget !== undefined) {
            normalTarget.forceActiveFocus(reason)
        } else {
            event.accepted = false
        }
    }

    RowLayout {
        id: nameAndIcon
        anchors.left: parent.left
        LayoutMirroring.enabled: false
        height: parent.height

        // Avatar button
        KirigamiComponents.AvatarButton {
            id: avatar
            visible: KConfig.KAuthorized.authorizeControlModule("kcm_users")

            Layout.fillHeight: true
            Layout.minimumWidth: height
            Layout.maximumWidth: height
            Layout.leftMargin: kickoff.backgroundMetrics.leftPadding

            // The same file path is reused when the picture changes.
            cache: false
            source: kuser.faceIconUrl

            // BigLinux: the applet ships no catalog, so this name is translated
            // from Kickoff's.
            text: i18ndc("plasma_applet_org.kde.plasma.kickoff", // qmllint disable unqualified
                "@action:button icon-only, for tooltip/Accessible", "Open user settings")
            name: kuser.fullName
            onClicked: KCM.KCMLauncher.openSystemSettings("kcm_users")

            // BigLinux: without these, Enter would reach the search field and
            // launch the selected app, and Up would move the grid selection.
            Keys.onEnterPressed: clicked()
            Keys.onReturnPressed: clicked()
            Keys.onUpPressed: event => {}

            Keys.onTabPressed: event => {
                tabSetFocus(event, kickoff.firstCentralPane);
            }
            // BigLinux: the header is the start of the chain, so go back to the panes.
            Keys.onBacktabPressed: event => {
                tabSetFocus(event, nextItemInFocusChain(), kickoff.lastCentralPane);
            }
            Keys.onRightPressed: event => {
                searchField.forceActiveFocus(Qt.TabFocusReason);
            }
            Keys.onDownPressed: event => {
                (kickoff.sideBar ?? kickoff.contentArea)?.forceActiveFocus(Qt.TabFocusReason);
            }

            // MouseArea to manage hover events
            MouseArea {
                id: avatarMouseArea
                anchors.fill: parent
                hoverEnabled: true
                z: 1

                // Change the cursor to a pointing hand when hovering
                cursorShape: Qt.PointingHandCursor

                // Handle hover enter event
                onEntered: {
                    searchField.visible = false
                    searchPlaceholder.visible = true
                    userInfo.visible = true
                    configureButton.visible = false // Hide leave buttons
                }

                // Handle hover exit event
                onExited: {
                    searchField.visible = true
                    searchPlaceholder.visible = false
                    userInfo.visible = false
                    configureButton.visible = true // Show leave buttons
                }
                onClicked: KCM.KCMLauncher.openSystemSettings("kcm_users")
            }
        }

        // User information container
        Item {
            id: userInfo
            visible: false
            Layout.fillHeight: true
            Layout.fillWidth: true
            z: 2

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 5



                Kirigami.Heading {
                    id: infoLabel
                    text: `${kuser.loginName}@${kuser.host}`
                    color: Kirigami.Theme.textColor
                    level: 5
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    horizontalAlignment: kickoff.paneSwap ? Text.AlignRight : Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter

                    Behavior on opacity {
                        NumberAnimation {
                            duration: Kirigami.Units.longDuration
                            easing.type: Easing.InOutQuad
                        }
                    }
                }
            }

            PC3.ToolTip.text: infoLabel.text
            PC3.ToolTip.delay: Kirigami.Units.toolTipDelay
            PC3.ToolTip.visible: infoLabel.truncated && containsMouse
        }
    }

    RowLayout {
        id: rowLayout
        spacing: root.spacing
        height: parent.height
        anchors {
            left: nameAndIcon.right
            right: parent.right
        }
        LayoutMirroring.enabled: false
        // BigLinux: nothing above the header, so keep Up away from the panes.
        Keys.onUpPressed: event => {}
        Keys.onDownPressed: event => {
            kickoff.contentArea?.forceActiveFocus(Qt.TabFocusReason);
        }

        PlasmaExtras.SearchField {
            id: searchField
            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
            Layout.fillWidth: true
            Layout.leftMargin: kickoff.backgroundMetrics.leftPadding + 10
            focus: true

            Binding {
                target: kickoff
                property: "searchField"
                value: searchField
                // there's only one header ever, so don't waste resources
                restoreMode: Binding.RestoreNone
            }
            Connections {
                target: kickoff
                function onExpandedChanged() {
                    if (!kickoff.expanded) {
                        searchField.clear()
                    }
                }
            }
            onTextEdited: {
                searchField.forceActiveFocus(Qt.ShortcutFocusReason)
            }
            Keys.priority: Keys.AfterItem
            Keys.forwardTo: {
                if (kickoff.contentArea === null) {
                    return []
                }
                if (kickoff.contentArea instanceof ListOfGridsView) {
                    // forward to grid inside of list, or down will skip the whole grid
                    return [kickoff.contentArea.view.currentItem?.view, kickoff.contentArea.view]
                }
                return kickoff.contentArea.view
            }
            Keys.onTabPressed: event => {
                tabSetFocus(event, nextItemInFocusChain(false));
            }
            // BigLinux: with the panes swapped, the leave buttons come before
            // the search field, so go back to the last of them.
            Keys.onBacktabPressed: event => {
                if (kickoff.paneSwap) {
                    configureButton.focusEnd(false)
                } else {
                    event.accepted = false
                }
            }
            Keys.onLeftPressed: event => {
                if (activeFocus) {
                    nextItemInFocusChain(kickoff.sideBarOnRight).forceActiveFocus(
                        Qt.application.layoutDirection === Qt.RightToLeft ? Qt.TabFocusReason : Qt.BacktabFocusReason)
                }
            }
            Keys.onRightPressed: event => {
                if (activeFocus) {
                    nextItemInFocusChain(!kickoff.sideBarOnRight).forceActiveFocus(
                        Qt.application.layoutDirection === Qt.RightToLeft ? Qt.BacktabFocusReason : Qt.TabFocusReason)
                }
            }
        }

        // Placeholder to maintain layout stability
        Item {
            id: searchPlaceholder
            visible: false
            Layout.fillWidth: true
        }

        // BigLinux: the leave buttons live in the header, not in the footer.
        // They are hidden while the pointer is over the avatar, which shows the
        // user name in their place.
        LeaveButtons {
            id: configureButton
            Layout.fillWidth: false
            Layout.leftMargin: kickoff.backgroundMetrics.leftPadding

            iconOnlyOverflowMenu: true
            tabTarget: kickoff.paneSwap ? searchField : kickoff.firstCentralPane
            backtabTarget: kickoff.paneSwap ? kickoff.lastCentralPane : null

            // Width the buttons may take before collapsing into the overflow menu.
            maximumWidth: root.width - nameAndIcon.width - searchField.Layout.leftMargin
                - kickoff.backgroundMetrics.leftPadding - root.spacing * 2
        }
    }
}
