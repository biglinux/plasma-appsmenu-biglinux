A menu for BigLinux based on the default KDE Plasma menu (Kickoff).

![alt text](./screenshots/normal.jpg)

## Relation to upstream Kickoff

The QML in `usr/share/plasma/plasmoids/org.biglinux.appsmenu/contents/` tracks
the Kickoff applet from `plasma-desktop`, currently rebased on the **Plasma 6.8**
branch:

    https://invent.kde.org/plasma/plasma-desktop/-/tree/Plasma/6.8/applets/kickoff

Every BigLinux-specific change on top of that base is marked with a
`// BigLinux:` comment, so a future rebase only has to re-apply those spots:

| File | BigLinux change |
| --- | --- |
| `main.qml` | 48px panel button, group separators always on, leave buttons as focus-chain boundary instead of the pin button, no Places models |
| `FullRepresentation.qml` | `ApplicationsPage` is the only page; fixed sidebar width, which Kickoff takes from its footer tabs; default popup height as it was with the footer |
| `NormalPage.qml`, `Footer.qml`, `PlacesPage.qml`, `HorizontalStackView.qml` | removed: there is no footer and no Places tab |
| `KickoffSingleton.qml` | no power management source, which only the Places tab read |
| `Header.qml` | avatar + search + leave buttons in the header; hovering the avatar shows `user@host`; overflow menu stays icon-only; keyboard chain between header and panes; typing anywhere in the header searches; Enter on the avatar opens the user settings |
| `LeaveButtons.qml` | `iconOnlyOverflowMenu` and `tabTarget` properties used by the header; Enter opens the overflow menu |
| `KickoffGridView.qml` | wider cells (1.8×), no side margins, two-cell default width; Down reaches a shorter last row |
| `KickoffListDelegate.qml` | symbolic/colour icon switch, small category icons, taller category rows |
| `KickoffListView.qml` | plain letter section headings, without the separator line; arrow keys step over hidden entries; no gap between categories while they switch on hover |
| `ApplicationsPage.qml` | "All Applications" entry hidden unless enabled, keyboard navigation skips it |
| `BasePage.qml` | no vertical rule between sidebar and content; nothing below the panes for the keyboard to reach |
| `AbstractKickoffItemDelegate.qml` | favorite actions translated from Kickoff's catalog, since the applet ships none |
| `ConfigGeneral.qml`, `config/main.xml` | `useSymbolicIcons` and `showAllApplications` options, no `systemApplications`; BigLinux defaults (grid view, hover to switch category, app name only, no "New!" badges, `big-favicon-new` icon); Kickoff's `Kicker.LauncherTheme` preview colour is left out, as Plasma 6.8.2 lacks it |

When rebasing, copy the upstream files over and re-apply the rows above.
