/*
    SPDX-FileCopyrightText: 2026 Matthias Berndt <matthias_berndt@gmx.de>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Templates as T
import org.kde.ksvg as KSvg
//NOTE: importing PlasmaCore is necessary in order to make KSvg load the current Plasma Theme
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.kirigami as Kirigami

// One segment of a SegmentedControl, showing one of its actions.
T.Button {
    id: control

    // The segments of the control, in order. Taken from the children of the
    // layout, as Repeater.itemAt() does not notify when items get created.
    readonly property list<Item> segments: parent ? parent.children.filter(child => child instanceof SegmentedButton) : []
    readonly property int position: segments.indexOf(control)
    readonly property bool isLast: position === segments.length - 1
    readonly property SegmentedButton nextSegment: isLast ? null : segments[position + 1] as SegmentedButton
    readonly property SegmentedButton previousSegment: position > 0 ? segments[position - 1] as SegmentedButton : null
    readonly property bool pressedLook: checked || down
    // Whether a frame is drawn around this segment.
    readonly property bool emphasized: checked || down || hovered || visualFocus

    // At least slightly wider than tall, so icon-only segments do not look cramped.
    implicitWidth: Math.max(Math.round(implicitHeight * 1.2),
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    // Let the focus and hover rings overlap the neighboring segments.
    z: visualFocus || hovered ? 1 : 0

    hoverEnabled: !Kirigami.Settings.tabletMode
    display: (action as Kirigami.Action)?.displayHint & Kirigami.DisplayHint.IconOnly
        ? T.AbstractButton.IconOnly : T.AbstractButton.TextBesideIcon
    spacing: Kirigami.Units.smallSpacing

    // From a frame with all borders, so the content does not move when
    // pressedFrame drops borders towards pressed neighbors.
    leftPadding: frameMetrics.fixedMargins.left
    rightPadding: frameMetrics.fixedMargins.right
    topPadding: frameMetrics.fixedMargins.top
    bottomPadding: frameMetrics.fixedMargins.bottom

    // As PlasmaComponents3.Button.
    Kirigami.Theme.inherit: false
    Kirigami.Theme.colorSet: Kirigami.Theme.Button

    Kirigami.MnemonicData.enabled: enabled && visible
    Kirigami.MnemonicData.controlType: Kirigami.MnemonicData.SecondaryControl
    Kirigami.MnemonicData.label: text

    Shortcut {
        // An explicit & in the text is handled by the button itself.
        enabled: !(RegExp(/\&[^\&]/).test(control.text))
        sequence: control.Kirigami.MnemonicData.sequence
        onActivated: control.animateClick()
    }

    // Icon-only segments show their text as tooltip.
    PlasmaComponents3.ToolTip.text: text
    PlasmaComponents3.ToolTip.visible: hovered && display === T.AbstractButton.IconOnly && text !== ""
    PlasmaComponents3.ToolTip.delay: Kirigami.Units.toolTipDelay

    Keys.onReturnPressed: animateClick()
    Keys.onEnterPressed: animateClick()
    Keys.onLeftPressed: event => moveFocus(-1, event)
    Keys.onRightPressed: event => moveFocus(1, event)

    // direction is -1 for left and 1 for right on screen; in mirrored
    // layouts the segments run from right to left.
    function moveFocus(direction: int, event: KeyEvent): void {
        const neighbor = segments[position + (mirrored ? -direction : direction)];
        if (neighbor) {
            neighbor.forceActiveFocus(Qt.TabFocusReason);
        } else {
            event.accepted = false;
        }
    }

    component SegmentFrame: KSvg.FrameSvgItem {
        // Frames drawn around the button extend outwards.
        property bool outside: false

        anchors {
            fill: parent
            leftMargin: outside ? -margins.left : 0
            topMargin: outside ? -margins.top : 0
            rightMargin: outside ? -margins.right : 0
            bottomMargin: outside ? -margins.bottom : 0
        }
        imagePath: "widgets/button"
    }

    contentItem: RowLayout {
        spacing: control.spacing

        Kirigami.Icon {
            Layout.alignment: Qt.AlignCenter
            visible: control.display !== T.AbstractButton.TextOnly && valid
            source: control.icon.name || control.icon.source
            implicitWidth: Kirigami.Units.iconSizes.small
            implicitHeight: Kirigami.Units.iconSizes.small
        }

        PlasmaComponents3.Label {
            Layout.alignment: Qt.AlignCenter
            visible: control.display !== T.AbstractButton.IconOnly && text !== ""
            // With the mnemonic underlined when Alt is held.
            text: control.Kirigami.MnemonicData.richTextLabel
        }
    }

    background: Item {
        // As PlasmaComponents3's ButtonBackground; labels and icons fade themselves.
        opacity: control.enabled ? 1 : 0.5
        layer.enabled: opacity < 1

        SegmentFrame {
            prefix: "focus"
            outside: true
            visible: control.visualFocus
        }

        SegmentFrame {
            id: frameMetrics
            prefix: "pressed"
            visible: false
        }

        SegmentFrame {
            // Pressed neighbors merge into one pressed area, without borders between them.
            readonly property bool joinsPrevious: control.previousSegment?.pressedLook ?? false
            readonly property bool joinsNext: control.nextSegment?.pressedLook ?? false
            prefix: "pressed"
            opacity: control.pressedLook ? 1 : 0
            enabledBorders: KSvg.FrameSvg.TopBorder | KSvg.FrameSvg.BottomBorder
                | ((control.mirrored ? joinsNext : joinsPrevious) ? 0 : KSvg.FrameSvg.LeftBorder)
                | ((control.mirrored ? joinsPrevious : joinsNext) ? 0 : KSvg.FrameSvg.RightBorder)
        }

        SegmentFrame {
            prefix: "hover"
            outside: true
            visible: control.hovered && !control.down && !control.checked
        }

        KSvg.SvgItem {
            // Between unemphasized segments, and within a merged pressed area.
            visible: !control.isLast && (!control.emphasized && !control.nextSegment.emphasized
            || control.pressedLook && control.nextSegment.pressedLook)
            // Anchors are mirrored automatically.
            anchors {
                right: parent.right
                verticalCenter: parent.verticalCenter
            }
            imagePath: "widgets/line"
            elementId: "vertical-line"
            implicitWidth: naturalSize.width
            implicitHeight: parent.height - control.topPadding - control.bottomPadding
        }
    }
}
