/*
    SPDX-FileCopyrightText: 2013 Sebastian Kügler <sebas@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#include "tooltipdialog.h"

#include <QDebug>
#include <QFile>
#include <QPlatformSurfaceEvent>
#include <QQmlEngine>
#include <QQuickItem>

#include <KWindowSystem>

#include "plasmaquick.h"
#include "plasmashellwaylandintegration.h"
#include "popupplasmawindow.h"
#include "tooltiparea.h"

ToolTipDialog::ToolTipDialog()
    : PopupPlasmaWindow(QStringLiteral("widgets/tooltip"))
    , m_engine(PlasmaQuick::globalEngine())
    , m_hideTimeout(-1)
    , m_interactive(false)
    , m_pinOpen(false)
    , m_closeWhenUnpinned(true)
    , m_owner(nullptr)
{
    Qt::WindowFlags flags = Qt::WindowDoesNotAcceptFocus | Qt::WindowStaysOnTopHint;
    flags |= Qt::FramelessWindowHint;
    PlasmaShellWaylandIntegration::get(this)->setRole(QtWayland::org_kde_plasma_surface::role_tooltip);
    PlasmaShellWaylandIntegration::get(this)->setTakesFocus(false);
    setFlags(flags);

    m_hideTimer.setSingleShot(true);
    connect(&m_hideTimer, &QTimer::timeout, this, [this]() {
        setVisible(false);
    });

    connect(this, &PlasmaQuick::PlasmaWindow::mainItemChanged, this, [this]() {
        if (m_lastMainItem) {
            disconnect(m_lastMainItem, &QQuickItem::implicitWidthChanged, this, &ToolTipDialog::updateSize);
            disconnect(m_lastMainItem, &QQuickItem::implicitHeightChanged, this, &ToolTipDialog::updateSize);
        }
        m_lastMainItem = mainItem();

        if (!m_lastMainItem) {
            return;
        }
        connect(m_lastMainItem, &QQuickItem::implicitWidthChanged, this, &ToolTipDialog::updateSize);
        connect(m_lastMainItem, &QQuickItem::implicitHeightChanged, this, &ToolTipDialog::updateSize);
        updateSize();
    });
}

ToolTipDialog::~ToolTipDialog()
{
}

void ToolTipDialog::updateSize()
{
    QScreen *s = screen();
    if (!s) {
        return;
    }
    QSize popupSize = QSize(mainItem()->implicitWidth(), mainItem()->implicitHeight());
    popupSize = popupSize.grownBy(padding());
    popupSize = popupSize.boundedTo(s->geometry().size());
    if (!popupSize.isEmpty()) {
        resize(popupSize);
    }
}

QQuickItem *ToolTipDialog::loadDefaultItem()
{
    if (!m_qmlObject) {
        QQmlComponent component(m_engine.get(), "org.kde.plasma.core", "DefaultToolTip");
        m_qmlObject = std::unique_ptr<QQuickItem>(qobject_cast<QQuickItem *>(component.create()));
    }
    return m_qmlObject.get();
}

void ToolTipDialog::showEvent(QShowEvent *event)
{
    keepalive();

    PlasmaQuick::PopupPlasmaWindow::showEvent(event);
}

void ToolTipDialog::hideEvent(QHideEvent *event)
{
    m_hideTimer.stop();
    PlasmaQuick::PopupPlasmaWindow::hideEvent(event);
}

bool ToolTipDialog::event(QEvent *e)
{
    if (e->type() == QEvent::Enter) {
        if (m_interactive || m_pinOpen) {
            m_closeWhenUnpinned = !m_interactive;
            m_hideTimer.stop();
        } else {
            setVisible(false);
        }
    } else if (e->type() == QEvent::Leave) {
        if (m_pinOpen) {
            m_closeWhenUnpinned = true;
        } else {
            dismiss();
        }
    } else if (e->type() == QEvent::TouchBegin && !m_interactive && !m_pinOpen) {
        QTouchEvent *te = static_cast<QTouchEvent *>(e);
        if (te->touchPointStates() & Qt::TouchPointPressed) {
            dismiss();
        }
    } else if (e->type() == QEvent::TabletPress && !m_interactive && !m_pinOpen) {
        QTabletEvent *te = static_cast<QTabletEvent *>(e);
        if (te->buttons() & Qt::TouchPointPressed) {
            dismiss();
        }
    }

    return PopupPlasmaWindow::event(e);
}

QObject *ToolTipDialog::owner() const
{
    return m_owner;
}

void ToolTipDialog::setOwner(QObject *owner)
{
    m_owner = owner;
}

void ToolTipDialog::dismiss()
{
    m_hideTimer.start(200);
}

void ToolTipDialog::keepalive()
{
    if (m_hideTimeout > 0) {
        m_hideTimer.start(m_hideTimeout);
    } else {
        m_hideTimer.stop();
    }
}

bool ToolTipDialog::interactive()
{
    return m_interactive;
}

void ToolTipDialog::setInteractive(bool interactive)
{
    m_interactive = interactive;
}

bool ToolTipDialog::pinOpen()
{
    return m_pinOpen;
}

void ToolTipDialog::setPinOpen(bool pin)
{
    m_pinOpen = pin;
    if (!pin && m_closeWhenUnpinned) {
        auto area = dynamic_cast<ToolTipArea *>(m_owner);
        if (area && !area->containsMouse()) {
            dismiss();
        }
    }
}

void ToolTipDialog::valueChanged(const QVariant &value)
{
    setPosition(value.toPoint());
}

void ToolTipDialog::setHideTimeout(int timeout)
{
    m_hideTimeout = timeout;
}

int ToolTipDialog::hideTimeout() const
{
    return m_hideTimeout;
}

#include "moc_tooltipdialog.cpp"
