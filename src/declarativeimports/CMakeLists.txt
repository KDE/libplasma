add_subdirectory(core)
add_subdirectory(kirigamiplasmastyle)
add_subdirectory(plasmacomponents3)

# Set up org.kde.plasma.components module
ecm_add_qml_module(plasmacomponents_plugin URI "org.kde.plasma.components"
    VERSION 3.0
    DEPENDENCIES
        "QtQuick.Controls"
        "org.kde.kirigami"
        "org.kde.ksvg"
        "org.kde.plasma.core"
        "org.kde.plasma.components.impl"
)
target_sources(plasmacomponents_plugin PRIVATE
    plasmacomponentsplugin.cpp
    plasmacomponentsplugin.h
)
target_link_libraries(plasmacomponents_plugin PRIVATE Qt6::Qml)
ecm_finalize_qml_module(plasmacomponents_plugin DESTINATION ${KDE_INSTALL_QMLDIR})

# Generate org.kde.plasma.components docs
ecm_generate_qdoc(plasmacomponents_plugin plasmacomponents.qdocconf)

add_subdirectory(plasmaextracomponents)
