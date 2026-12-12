cmake_minimum_required(VERSION 3.16)

project(qml_hello VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.5)

if(Qt6_VERSION VERSION_GREATER_EQUAL 6.8)
    qt_policy(SET QTP0004 NEW)
endif()

qt_add_executable(app_hello
    inc/Backend.h
    src/main.cpp
)

set_source_files_properties(
    qml/AppTheme/M3Color.qml
    qml/AppTheme/M3Shape.qml
    qml/AppTheme/M3Spacing.qml
    qml/AppTheme/M3Typography.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(app_hello
    URI HelloApp
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/AppTheme/M3Color.qml
        qml/AppTheme/M3Shape.qml
        qml/AppTheme/M3Spacing.qml
        qml/AppTheme/M3Typography.qml
)

qt_add_resources(app_hello "app_fonts"
    BIG_RESOURCES
    PREFIX "/"
    FILES
        assets/fonts/NotoSansTC-VariableFont_wght.ttf
)

target_include_directories(app_hello
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/inc
)

target_link_libraries(app_hello
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
)