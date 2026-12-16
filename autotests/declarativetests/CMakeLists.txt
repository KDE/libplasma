# SPDX-FileCopyrightText: 2024 Fushan Wen <qydwhotmail@gmail.com>
# SPDX-License-Identifier: BSD-3-Clause

add_executable(qmltest qmltest.cpp)
target_link_libraries(qmltest Qt::QuickTest Qt::Qml Plasma::Plasma)

add_test(
    NAME bug485688test
    COMMAND qmltest -import ${CMAKE_BINARY_DIR}/bin -input "${CMAKE_CURRENT_SOURCE_DIR}/bug485688.qml"
)

add_test(
    NAME tooltiptest
    COMMAND qmltest -import ${CMAKE_BINARY_DIR}/bin -input "${CMAKE_CURRENT_SOURCE_DIR}/tooltiptest.qml"
)

add_test(
    NAME slidertickmarkstest
    COMMAND qmltest -import ${CMAKE_BINARY_DIR}/bin -input "${CMAKE_CURRENT_SOURCE_DIR}/slidertickmarks.qml"
)

add_test(
    NAME segmentedcontroltest
    COMMAND qmltest -import ${CMAKE_BINARY_DIR}/bin -input "${CMAKE_CURRENT_SOURCE_DIR}/segmentedcontrol.qml"
)
