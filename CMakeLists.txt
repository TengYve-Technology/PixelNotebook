cmake_minimum_required(VERSION 3.16)
project(PixelNotebook VERSION 0.1 LANGUAGES CXX)

set_target_properties(PixelNotebook PROPERTIES WIN32_EXECUTABLE TRUE)

set(CMAKE_PREFIX_PATH "C:/Users/Administrator/Qit/qt-6.12.1-desktop/6.12.1/msvc2022_64")

set(CMAKE_CXX_STANDARD 17)cmake_minimum_required(VERSION 3.16)
project(PixelNotebook VERSION 0.1 LANGUAGES CXX)

# 如果用户没有通过命令行指定 CMAKE_PREFIX_PATH，尝试自动查找系统中的 Qt6
if(NOT DEFINED CMAKE_PREFIX_PATH)
    message(STATUS "CMAKE_PREFIX_PATH not set, trying to find Qt6 automatically...")
endif()

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS Quick)
qt_standard_project_setup()

qt_add_executable(PixelNotebook main.cpp)
qt_add_qml_module(PixelNotebook 
    URI PixelNotebook 
    VERSION 1.0 
    QML_FILES 
        Main.qml
)
target_link_libraries(PixelNotebook PRIVATE Qt6::Quick)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 REQUIRED COMPONENTS Quick)
qt_standard_project_setup()

qt_add_executable(PixelNotebook main.cpp)
qt_add_qml_module(PixelNotebook 
    URI PixelNotebook
    VERSION 1.0 
    QML_FILES 
        Main.qml
)

target_link_libraries(PixelNotebook PRIVATE Qt6::Quick) # 改这里