/*
    SPDX-FileCopyrightText: 2012 Marco Martin <mart@kde.org>

    SPDX-License-Identifier: GPL-2.0-or-later
*/

#ifndef PLASMAQUICKCONTAINMENTVIEW_H
#define PLASMAQUICKCONTAINMENTVIEW_H

#include "plasma/containment.h"
#include "plasma/corona.h"
#include <plasmaquick/plasmaquick_export.h>

#include <QQmlComponent>
#include <QQuickWindow>

//
//  W A R N I N G
//  -------------
//
// This file is not part of the public Plasma API.  It exists purely as an
// implementation detail.  This header file may change from version to
// version without notice, or even be removed.
//
// We mean it.
//

namespace PlasmaQuick
{
class ContainmentViewPrivate;

class PLASMAQUICK_EXPORT ContainmentView : public QQuickWindow
{
    Q_OBJECT
    Q_PROPERTY(Plasma::Types::Location location READ location WRITE setLocation NOTIFY locationChanged)
    Q_PROPERTY(Plasma::Types::FormFactor formFactor READ formFactor NOTIFY formFactorChanged)
    Q_PROPERTY(QRectF screenGeometry READ screenGeometry NOTIFY screenGeometryChanged)

public:
    /*!
     * \a corona the corona of this view
     *
     * \a parent the QWindow this ContainmentView is parented to
     **/
    explicit ContainmentView(Plasma::Corona *corona, QWindow *parent = nullptr);
    ~ContainmentView() override;

    /*!
     * Unassign any containment UI from this view, then delete it
     */
    void destroy();

    /*!
     * Returns the corona of this view
     **/
    Plasma::Corona *corona() const;

    /*!
     * sets the containment for this view
     * \a cont the containment of this view
     **/
    void setContainment(Plasma::Containment *cont);

    /*!
     * Returns the containment of this ContainmentView
     **/
    Plasma::Containment *containment() const;

    /*!
     * Whether this view shows a containment that another view already shows, like a panel
     * shown on all screens. An additional view has items of its own for the containment and
     * its applets, which are deleted with the view. Set it before setContainment().
     **/
    void setAdditionalView(bool additional);
    bool isAdditionalView() const;

    /*!
     * Returns the item of the containment in this view, creating it if needed.
     **/
    QQuickItem *containmentItem() const;

    /*!
     * Returns the location of this ContainmentView
     **/
    Plasma::Types::Location location() const;

    /*!
     * Sets the location of the ContainmentView
     * \a location the location of the ContainmentView
     **/
    void setLocation(Plasma::Types::Location location);

    /*!
     * Returns the formfactor of the ContainmentView
     **/
    Plasma::Types::FormFactor formFactor() const;

    /*!
     * Returns the screenGeometry of the ContainmentView
     **/
    QRectF screenGeometry();

    QQuickItem *rootObject() const;

    QQmlContext *rootContext() const;

    void setSource(const QUrl &url);

protected:
    void resizeEvent(QResizeEvent *e) override;

protected Q_SLOTS:
    /*!
     * It will be called when the configuration is requested
     */
    virtual void showConfigurationInterface(Plasma::Applet *applet);

Q_SIGNALS:
    /*!
     * emitted when the location is changed
     **/
    void locationChanged(Plasma::Types::Location location);

    /*!
     * emitted when the formfactor is changed
     **/
    void formFactorChanged(Plasma::Types::FormFactor formFactor);

    /*!
     * emitted when the containment is changed
     **/
    void containmentChanged();

    /*!
     * emitted when the screenGeometry is changed
     **/
    void screenGeometryChanged();

    void statusChanged(QQmlComponent::Status status);

private:
    ContainmentViewPrivate *const d;
    Q_PRIVATE_SLOT(d, void updateDestroyed(bool))
    friend class ContainmentViewPrivate;
};

}

#endif // CONTAINMENTVIEW_H
