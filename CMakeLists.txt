cmake_minimum_required(VERSION 3.16)

get_filename_component(DIR_NAME "${CMAKE_CURRENT_SOURCE_DIR}" NAME)

project(${DIR_NAME} VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Core Gui Qml Quick QuickControls2)

qt_standard_project_setup(REQUIRES 6.5)

if(Qt6_VERSION VERSION_GREATER_EQUAL 6.8)
    qt_policy(SET QTP0004 NEW)
endif()

# 定義 QML 模組的 URI
set(QML_MODULE_URI "AppModule")

qt_add_executable(${PROJECT_NAME}
    inc/Backend.h
    src/main.cpp
)

set_source_files_properties(
    qml/AppTheme/M3Color.qml
    qml/AppTheme/M3Motion.qml
    qml/AppTheme/M3Shape.qml
    qml/AppTheme/M3Spacing.qml
    qml/AppTheme/M3Typography.qml
    PROPERTIES
        QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(${PROJECT_NAME}
    URI ${QML_MODULE_URI}
    VERSION 1.0
    QML_FILES
        qml/Main.qml
        qml/M3PreviewPage.qml
        qml/AppTheme/m3_engine.mjs
        qml/AppTheme/M3Button.qml
        qml/AppTheme/M3Card.qml
        qml/AppTheme/M3Color.qml
        qml/AppTheme/M3Dialog.qml
        qml/AppTheme/M3Icon.qml
        qml/AppTheme/M3Motion.qml
        qml/AppTheme/M3NavigationRail.qml
        qml/AppTheme/M3Shape.qml
        qml/AppTheme/M3Slider.qml
        qml/AppTheme/M3Snackbar.qml
        qml/AppTheme/M3Spacing.qml
        qml/AppTheme/M3StateLayer.qml
        qml/AppTheme/M3Switch.qml
        qml/AppTheme/M3Text.qml
        qml/AppTheme/M3TextField.qml
        qml/AppTheme/M3Typography.qml
)

qt_add_resources(${PROJECT_NAME} "app_fonts"
    BIG_RESOURCES
    PREFIX "/fonts"
    BASE "assets/fonts"
    FILES
        assets/fonts/NotoSansTC-VariableFont_wght.ttf
        assets/fonts/MaterialSymbolsRounded.ttf
)

target_compile_definitions(${PROJECT_NAME}
    PRIVATE
        QML_MODULE_URI="${QML_MODULE_URI}"
)

target_include_directories(${PROJECT_NAME}
    PRIVATE
        ${CMAKE_CURRENT_SOURCE_DIR}/inc
)

target_link_libraries(${PROJECT_NAME}
    PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Quick
        Qt6::QuickControls2
)