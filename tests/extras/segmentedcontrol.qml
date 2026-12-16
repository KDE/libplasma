/*
    SPDX-FileCopyrightText: 2026 Matthias Berndt <matthias_berndt@gmx.de>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.extras as PlasmaExtras

Rectangle {
    width: layout.implicitWidth + 2 * Kirigami.Units.gridUnit
    height: layout.implicitHeight + 2 * Kirigami.Units.gridUnit
    color: Kirigami.Theme.backgroundColor

    GridLayout {
        id: layout
        anchors.centerIn: parent
        columns: 2
        rowSpacing: Kirigami.Units.largeSpacing
        columnSpacing: Kirigami.Units.gridUnit

        PlasmaComponents3.Label { text: "Not checkable:" }
        PlasmaExtras.SegmentedControl {
            actions: [
                Kirigami.Action { text: "Cut"; icon.name: "edit-cut-symbolic" },
                Kirigami.Action { text: "Copy"; icon.name: "edit-copy-symbolic" },
                Kirigami.Action { text: "Paste"; icon.name: "edit-paste-symbolic" }
            ]
        }

        PlasmaComponents3.Label { text: "Checkable:" }
        PlasmaExtras.SegmentedControl {
            actions: [
                Kirigami.Action { text: "Bold"; icon.name: "format-text-bold-symbolic"; checkable: true },
                Kirigami.Action { text: "Italic"; icon.name: "format-text-italic-symbolic"; checkable: true },
                Kirigami.Action { text: "Underline"; icon.name: "format-text-underline-symbolic"; checkable: true }
            ]
        }

        PlasmaComponents3.Label { text: "Exclusive:" }
        PlasmaExtras.SegmentedControl {
            exclusive: true
            actions: [
                Kirigami.Action { text: "Day"; checkable: true; checked: true },
                Kirigami.Action { text: "Week"; checkable: true },
                Kirigami.Action { text: "Month"; checkable: true }
            ]
        }

        PlasmaComponents3.Label { text: "Exclusive, icons only:" }
        PlasmaExtras.SegmentedControl {
            exclusive: true
            actions: [
                Kirigami.Action { text: "Light"; icon.name: "weather-clear-symbolic"; displayHint: Kirigami.DisplayHint.IconOnly; checkable: true; checked: true },
                Kirigami.Action { text: "Automatic"; icon.name: "clock-symbolic"; displayHint: Kirigami.DisplayHint.IconOnly; checkable: true },
                Kirigami.Action { text: "Dark"; icon.name: "weather-clear-night-symbolic"; displayHint: Kirigami.DisplayHint.IconOnly; checkable: true }
            ]
        }

        PlasmaComponents3.Label { text: "Right-to-left:" }
        PlasmaExtras.SegmentedControl {
            LayoutMirroring.enabled: true
            LayoutMirroring.childrenInherit: true
            exclusive: true
            actions: [
                Kirigami.Action { text: "First"; checkable: true; checked: true },
                Kirigami.Action { text: "Second"; checkable: true },
                Kirigami.Action { text: "Third"; checkable: true }
            ]
        }
    }
}
