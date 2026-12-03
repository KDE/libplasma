# Set up org.kde.plasma.components.impl module
ecm_add_qml_module(plasmacomponents_impl URI "org.kde.plasma.components.impl" VERSION 3.0 GENERATE_PLUGIN_SOURCE)
# Add private sources
ecm_target_qml_sources(plasmacomponents_impl VERSION 3.0 PRIVATE PATH private SOURCES
    private/ButtonBackground.qml
    private/ButtonContent.qml
    private/ButtonFocus.qml
    private/ButtonHover.qml
    private/ButtonShadow.qml
    private/DefaultListItemBackground.qml
    private/FlatButtonBackground.qml
    private/IconLabel.qml
    private/RaisedButtonBackground.qml
    private/RoundShadow.qml
    private/TextFieldFocus.qml
)
# Add mobile text action sources
# Singletons can't be PRIVATE/QT_QML_INTERNAL_TYPE
set_source_files_properties(mobiletextselection/MobileTextActionsToolBar.qml PROPERTIES QT_QML_SINGLETON_TYPE TRUE)
ecm_target_qml_sources(plasmacomponents_impl VERSION 3.0 PATH mobiletextselection SOURCES
    mobiletextselection/MobileCursor.qml
    mobiletextselection/MobileTextActionsToolBar.qml
    mobiletextselection/MobileTextActionsToolBarImpl.qml
)
# Add public sources
ecm_target_qml_sources(plasmacomponents_impl VERSION 3.0 SOURCES
    AbstractButton.qml
    BusyIndicator.qml
    Button.qml
    CheckBox.qml
    CheckDelegate.qml
    # CheckIndicator.qml should really be private, but has been public for a long time.
    CheckIndicator.qml
    ComboBox.qml
    Container.qml
    Control.qml
    Dial.qml
    Dialog.qml
    DialogButtonBox.qml
    Drawer.qml
    Frame.qml
    GroupBox.qml
    ItemDelegate.qml
    Label.qml
    Menu.qml
    MenuItem.qml
    MenuSeparator.qml
    Page.qml
    PageIndicator.qml
    Pane.qml
    Popup.qml
    ProgressBar.qml
    RadioButton.qml
    RadioDelegate.qml
    # RadioIndicator.qml should really be private, but has been public for a long time.
    RadioIndicator.qml
    RangeSlider.qml
    RoundButton.qml
    ScrollBar.qml
    ScrollView.qml
    Slider.qml
    SpinBox.qml
    StackView.qml
    SwipeView.qml
    Switch.qml
    SwitchDelegate.qml
    # SwitchIndicator.qml should really be private, but has been public for a long time.
    SwitchIndicator.qml
    TabBar.qml
    TabButton.qml
    TextArea.qml
    TextField.qml
    ToolBar.qml
    ToolButton.qml
    ToolTip.qml
)
ecm_finalize_qml_module(plasmacomponents_impl DESTINATION ${KDE_INSTALL_QMLDIR})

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
