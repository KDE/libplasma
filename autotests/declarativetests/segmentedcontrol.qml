/*
    SPDX-FileCopyrightText: 2026 Marco Martin <notmart@gmail.com>
    SPDX-FileCopyrightText: 2026 Matthias Berndt <matthias_berndt@gmx.de>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

import QtQuick
import QtQuick.Templates as T
import QtTest
import org.kde.kirigami as Kirigami
import org.kde.plasma.extras as PlasmaExtras

// Follows the tests of Kirigami's SegmentedControl, as both share their API.
TestCase {
    id: root

    name: "SegmentedControl"
    visible: true
    when: windowShown

    width: 500
    height: 500

    Component {
        id: segmentedControlComponent
        PlasmaExtras.SegmentedControl {}
    }

    Component {
        id: actionComponent
        Kirigami.Action {}
    }

    function createAction(checkable, properties = {}) {
        const action = createTemporaryObject(actionComponent, root, Object.assign({
            text: "Action",
            checkable: checkable,
        }, properties));
        // Not as initial property: Qt 6.12 no longer accepts the grouped icon there.
        action.icon.name = "document-new";
        return action;
    }

    function createControl(checkable, exclusive, properties = {}) {
        const control = createTemporaryObject(segmentedControlComponent, root, properties);
        verify(control);
        control.actions = [createAction(checkable), createAction(checkable), createAction(checkable)];
        control.exclusive = exclusive;
        waitForItemPolished(control.contentItem);
        return control;
    }

    function controlButtons(control) {
        return control.contentItem.children.filter(child => child.checkable !== undefined);
    }

    function test_notCheckable() {
        const control = createControl(false, false);
        const buttons = controlButtons(control);
        compare(buttons.length, 3);
        for (const button of buttons) {
            verify(!button.checkable);
            compare(button.Accessible.role, Accessible.Button);
        }
        // Clicking a non-checkable button must not leave it checked.
        mouseClick(buttons[0]);
        verify(!buttons[0].checked);
    }

    function test_checkable() {
        const control = createControl(true, false);
        const buttons = controlButtons(control);
        compare(buttons.length, 3);
        for (const button of buttons) {
            verify(button.checkable);
        }
        // Several buttons can be checked at once.
        mouseClick(buttons[0]);
        verify(buttons[0].checked);
        mouseClick(buttons[1]);
        verify(buttons[0].checked);
        verify(buttons[1].checked);
        // And they can be unchecked again.
        mouseClick(buttons[0]);
        verify(!buttons[0].checked);
        verify(buttons[1].checked);
        compare(control.checkedAction, null);
    }

    function test_exclusive() {
        const control = createControl(true, true);
        const buttons = controlButtons(control);
        compare(buttons.length, 3);
        for (const button of buttons) {
            compare(button.Accessible.role, Accessible.RadioButton);
        }
        // Only one button can be checked at a time.
        mouseClick(buttons[0]);
        verify(buttons[0].checked);
        verify(!buttons[1].checked);
        mouseClick(buttons[1]);
        verify(!buttons[0].checked);
        verify(buttons[1].checked);
        verify(!buttons[2].checked);
        mouseClick(buttons[2]);
        verify(!buttons[0].checked);
        verify(!buttons[1].checked);
        verify(buttons[2].checked);
        compare(control.checkedAction, control.actions[2]);
        // Clicking the checked button again keeps it checked.
        mouseClick(buttons[2]);
        verify(buttons[2].checked);
        compare(control.checkedAction, control.actions[2]);
        // Checking an action from elsewhere unchecks the others, too.
        control.actions[0].checked = true;
        verify(buttons[0].checked);
        verify(!buttons[2].checked);
        compare(control.checkedAction, control.actions[0]);
    }

    function test_iconOnly() {
        const control = createControl(false, false);
        control.actions = [
            createAction(false, { displayHint: Kirigami.DisplayHint.IconOnly, text: "Icon only" }),
            createAction(false, { text: "With text" }),
        ];
        waitForItemPolished(control.contentItem);
        const buttons = controlButtons(control);
        compare(buttons[0].display, T.AbstractButton.IconOnly);
        // The text is kept, for the tooltip and assistive technology.
        compare(buttons[0].text, "Icon only");
        compare(buttons[1].display, T.AbstractButton.TextBesideIcon);
        verify(buttons[0].width < buttons[1].width);
    }

    function test_arrowKeys_data() {
        return [
            { tag: "left-to-right", mirrored: false },
            { tag: "right-to-left", mirrored: true },
        ];
    }

    function test_arrowKeys(data) {
        const control = createControl(true, true);
        control.LayoutMirroring.enabled = data.mirrored;
        control.LayoutMirroring.childrenInherit = true;
        waitForItemPolished(control.contentItem);
        const buttons = controlButtons(control);
        compare(buttons[0].mirrored, data.mirrored);
        // In mirrored layouts, the first segment is on the right.
        compare(buttons[0].x > buttons[1].x, data.mirrored);
        const forward = data.mirrored ? Qt.Key_Left : Qt.Key_Right;
        const backward = data.mirrored ? Qt.Key_Right : Qt.Key_Left;
        buttons[0].forceActiveFocus(Qt.TabFocusReason);
        keyClick(forward);
        verify(buttons[1].activeFocus);
        keyClick(forward);
        verify(buttons[2].activeFocus);
        // At the end, the key is left to whatever comes next.
        keyClick(forward);
        verify(buttons[2].activeFocus);
        keyClick(backward);
        verify(buttons[1].activeFocus);
        // Arrow keys only move the focus; Space selects.
        verify(!buttons[1].checked);
        keyClick(Qt.Key_Space);
        verify(buttons[1].checked);
    }

    function test_disabled() {
        const control = createControl(true, false);
        control.actions[1].enabled = false;
        const buttons = controlButtons(control);
        verify(!buttons[1].enabled);
        compare(buttons[1].background.opacity, 0.5);
        compare(buttons[0].background.opacity, 1);
        mouseClick(buttons[1]);
        verify(!buttons[1].checked);
    }

    function test_colorSet() {
        const control = createControl(false, false);
        for (const button of controlButtons(control)) {
            compare(button.Kirigami.Theme.colorSet, Kirigami.Theme.Button);
        }
    }

    function test_mnemonic() {
        const control = createControl(false, false);
        control.actions = [createAction(false, { text: "&Bold" })];
        waitForItemPolished(control.contentItem);
        const label = controlButtons(control)[0].contentItem.children.find(child => child instanceof Text);
        verify(label.visible);
        // The & marks the mnemonic and is not shown.
        verify(!label.text.includes("&"), label.text);
        verify(label.text.includes("Bold"), label.text);
    }

    function test_tabFocus() {
        const exclusive = createControl(true, true);
        let buttons = controlButtons(exclusive);
        // Nothing checked: Tab reaches the first segment only.
        compare(buttons.map(button => button.focusPolicy), [Qt.StrongFocus, Qt.ClickFocus, Qt.ClickFocus]);
        mouseClick(buttons[1]);
        // Then only the checked one.
        compare(buttons.map(button => button.focusPolicy), [Qt.ClickFocus, Qt.StrongFocus, Qt.ClickFocus]);
        buttons[1].forceActiveFocus(Qt.TabFocusReason);
        keyClick(Qt.Key_Tab);
        verify(!buttons[0].activeFocus && !buttons[2].activeFocus);

        // Without exclusive, every segment is a Tab stop.
        const independent = createControl(true, false);
        buttons = controlButtons(independent);
        compare(buttons.map(button => button.focusPolicy), [Qt.StrongFocus, Qt.StrongFocus, Qt.StrongFocus]);
    }

    function test_focusForwarding() {
        const before = createTemporaryObject(focusTargetComponent, root);
        const after = createTemporaryObject(focusTargetComponent, root);
        const control = createControl(true, true);
        control.KeyNavigation.left = before;
        control.KeyNavigation.right = after;
        const buttons = controlButtons(control);
        mouseClick(buttons[1]);
        // Focus given to the control goes to the checked segment ...
        after.forceActiveFocus();
        control.forceActiveFocus();
        verify(buttons[1].activeFocus);
        // ... and the arrow keys leave the control at its ends.
        keyClick(Qt.Key_Left);
        verify(buttons[0].activeFocus);
        keyClick(Qt.Key_Left);
        verify(before.activeFocus);
        control.forceActiveFocus();
        keyClick(Qt.Key_Right);
        keyClick(Qt.Key_Right);
        verify(after.activeFocus);
    }

    Component {
        id: focusTargetComponent
        Item {
            activeFocusOnTab: true
        }
    }

    Component {
        id: defaultPropertyComponent
        PlasmaExtras.SegmentedControl {
            Kirigami.Action { text: "Zero" }
            Kirigami.Action { text: "One" }
        }
    }

    SignalSpy {
        id: triggeredSpy
        signalName: "triggered"
    }

    function test_defaultPropertyAndTriggered() {
        const control = createTemporaryObject(defaultPropertyComponent, root);
        waitForItemPolished(control.contentItem);
        const buttons = controlButtons(control);
        compare(buttons.map(button => button.text), ["Zero", "One"]);
        triggeredSpy.clear();
        triggeredSpy.target = control;
        mouseClick(buttons[1]);
        compare(triggeredSpy.count, 1);
        compare(triggeredSpy.signalArguments[0][0], control.actions[1]);
    }

    Component {
        id: boundControlComponent
        PlasmaExtras.SegmentedControl {
            id: bound
            // The checked state is bound to state kept elsewhere, as an applet would do.
            property int selected: 1
            exclusive: true
            actions: [
                Kirigami.Action { text: "Zero"; checkable: true; checked: bound.selected === 0; onTriggered: bound.selected = 0 },
                Kirigami.Action { text: "One"; checkable: true; checked: bound.selected === 1; onTriggered: bound.selected = 1 },
                Kirigami.Action { text: "Two"; checkable: true; checked: bound.selected === 2; onTriggered: bound.selected = 2 }
            ]
        }
    }

    function test_boundCheckedState() {
        const control = createTemporaryObject(boundControlComponent, root);
        waitForItemPolished(control.contentItem);
        const buttons = controlButtons(control);
        verify(buttons[1].checked);
        // A click updates the state ...
        mouseClick(buttons[2]);
        compare(control.selected, 2);
        verify(buttons[2].checked);
        verify(!buttons[1].checked);
        // ... and changes of the state still reach the buttons afterwards.
        control.selected = 0;
        verify(buttons[0].checked);
        verify(!buttons[2].checked);
    }
}
