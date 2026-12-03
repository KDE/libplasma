// SPDX-FileCopyrightText: 2026 Noah Davis <noahadvs@gmail.comm>
// SPDX-License-Identifier: LGPL-2.0-or-later

#include "plasmacomponentsplugin.h"

PlasmaComponentsPlugin::PlasmaComponentsPlugin(QObject *parent)
    : QQmlExtensionPlugin(parent)
{
}

void PlasmaComponentsPlugin::registerTypes(const char *uri)
{
    Q_ASSERT(uri == s_plasmaComponentsUri);
    m_importUri = qgetenv("PLASMA_COMPONENTS_IMPORT_URI");
    if (m_importUri.isEmpty()) {
        m_importUri = "org.kde.plasma.components.impl";
    }
    qmlRegisterModuleImport(uri, QQmlModuleImportModuleAny, m_importUri.constData(), QQmlModuleImportLatest, QQmlModuleImportAuto);
}

void PlasmaComponentsPlugin::unregisterTypes()
{
    qmlUnregisterModuleImport(s_plasmaComponentsUri.data(),
                              QQmlModuleImportModuleAny,
                              m_importUri.constData(),
                              QQmlModuleImportLatest,
                              QQmlModuleImportAuto);
}

#include "moc_plasmacomponentsplugin.cpp"
