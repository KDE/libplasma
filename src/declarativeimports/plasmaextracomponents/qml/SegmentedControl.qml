/*
    SPDX-FileCopyrightText: 2026 Matthias Berndt <matthias_berndt@gmx.de>

    SPDX-License-Identifier: LGPL-2.0-or-later
*/

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Templates as T
import org.kde.ksvg as KSvg
//NOTE: importing PlasmaCore is necessary in order to make KSvg load the current Plasma Theme
import org.kde.plasma.core as PlasmaCore
import "private" as Private

/*!
  \qmltype SegmentedControl
  \inqmlmodule org.kde.plasma.extras
  \inherits Control

  \brief A row of buttons for related actions, joined into a single button with segments.

  Each action is shown as one segment. Actions that are not checkable behave
  like push buttons, checkable ones like toggle buttons. With \l exclusive
  set, at most one of the checkable actions is checked at a time, which makes
  the control a compact choice between a few options.

  Segments show the icon and the text of their action. For icon-only
  segments, use a Kirigami.Action with \c{displayHint: Kirigami.DisplayHint.IconOnly};
  its text is then shown as tooltip and used as accessible name.

  The API matches Kirigami's SegmentedControl, so code can move between the two.

  Example usage:
  \qml
  import org.kde.kirigami as Kirigami
  import org.kde.plasma.extras as PlasmaExtras

  PlasmaExtras.SegmentedControl {
      exclusive: true
      actions: [
          Kirigami.Action {
              icon.name: "view-list-icons-symbolic"
              text: i18ndc("your_app_name", "@action:button", "Icons")
              displayHint: Kirigami.DisplayHint.IconOnly
              checkable: true
              checked: true
          },
          Kirigami.Action {
              icon.name: "view-list-details-symbolic"
              text: i18ndc("your_app_name", "@action:button", "Details")
              displayHint: Kirigami.DisplayHint.IconOnly
              checkable: true
          }
      ]
  }
  \endqml

  \since 6.9
 */
T.Control {
    id: root

    /*!
      \brief The actions shown as segments, in order.

      This is the default property.
     */
    default property alias actions: actionGroup.actions

    /*!
      \brief Whether at most one of the checkable actions can be checked at a time.

      The default is \c false.
     */
    property alias exclusive: actionGroup.exclusive

    /*!
      \brief The checked action if \l exclusive is set, otherwise \c null.
     */
    readonly property alias checkedAction: actionGroup.checkedAction

    /*!
      \brief Emitted when one of the \l actions is triggered.
     */
    signal triggered(action: T.Action)

    implicitWidth: Math.max(implicitBackgroundWidth + leftInset + rightInset,
                            implicitContentWidth + leftPadding + rightPadding)
    implicitHeight: Math.max(implicitBackgroundHeight + topInset + bottomInset,
                             implicitContentHeight + topPadding + bottomPadding)

    padding: 0

    Accessible.role: Accessible.Grouping

    // Focus given to the control itself, e.g. by KeyNavigation, goes on to the
    // segment that Tab would reach.
    onActiveFocusChanged: {
        if (activeFocus && Window.activeFocusItem === root) {
            contentItem.children.find(segment => segment.activeFocusOnTab)?.forceActiveFocus(Qt.TabFocusReason);
        }
    }

    T.ActionGroup {
        id: actionGroup
        exclusive: false
        onTriggered: action => root.triggered(action)
    }

    contentItem: Row {
        Repeater {
            model: root.actions
            delegate: Private.SegmentedButton {
                required property T.Action modelData
                required property int index

                action: modelData
                // In an exclusive group, Tab only reaches the checked segment (or the
                // first one); the arrow keys move between the segments. The focused
                // segment stays a Tab stop, which Qt requires anyway.
                focusPolicy: !(root.exclusive && action.checkable) || checked || activeFocus || (!root.checkedAction && index === 0)
                    ? Qt.StrongFocus : Qt.ClickFocus
                Accessible.role: root.exclusive && action.checkable ? Accessible.RadioButton : Accessible.Button
            }
        }
    }

    background: KSvg.FrameSvgItem {
        imagePath: "widgets/button"
        prefix: "normal"

        KSvg.FrameSvgItem {
            anchors {
                fill: parent
                leftMargin: -margins.left
                topMargin: -margins.top
                rightMargin: -margins.right
                bottomMargin: -margins.bottom
            }
            // Behind the parent frame.
            z: -1
            imagePath: "widgets/button"
            prefix: "shadow"
        }
    }
}
