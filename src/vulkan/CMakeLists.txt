# The vulkan-1.dll that goes in the package. An app of the console has no Vulkan loader, and Mesa's Dozen
# (vulkan_dzn.dll) only answers to one. This DLL stands in for it: it exports the Vulkan functions the game calls by
# name and hands each one over to Dozen. generate.py writes it, from the prototypes in Khronos's headers and the
# list in functions.txt.
#
# tools/compilar.ps1 builds it, with Visual Studio's "store" environment and
# -DVulkan_INCLUDE_DIR=<Vulkan-Headers/include>.
cmake_minimum_required(VERSION 3.20)
project(vulkan_bridge CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Python3 REQUIRED COMPONENTS Interpreter)
set(Vulkan_INCLUDE_DIR "" CACHE PATH "The include folder of Khronos's Vulkan-Headers")

set(BRIDGE_CPP "${CMAKE_CURRENT_BINARY_DIR}/vulkan_bridge.cpp")
set(BRIDGE_DEF "${CMAKE_CURRENT_BINARY_DIR}/vulkan-1.def")
add_custom_command(
    OUTPUT "${BRIDGE_CPP}" "${BRIDGE_DEF}"
    COMMAND Python3::Interpreter "${CMAKE_CURRENT_SOURCE_DIR}/generate.py" "${Vulkan_INCLUDE_DIR}"
            "${CMAKE_CURRENT_SOURCE_DIR}/functions.txt" "${BRIDGE_CPP}" "${BRIDGE_DEF}"
    DEPENDS "${CMAKE_CURRENT_SOURCE_DIR}/generate.py" "${CMAKE_CURRENT_SOURCE_DIR}/functions.txt"
    COMMENT "Writing the Vulkan bridge")

add_library(vulkan_bridge SHARED "${BRIDGE_CPP}" "${BRIDGE_DEF}")
target_include_directories(vulkan_bridge PRIVATE "${Vulkan_INCLUDE_DIR}")
target_compile_options(vulkan_bridge PRIVATE /EHsc /utf-8 /W3)
# CMake's Ninja generator does not mark what it links for WindowsStore as an app's, and the console asks for the mark.
target_link_options(vulkan_bridge PRIVATE /APPCONTAINER)
set_target_properties(vulkan_bridge PROPERTIES OUTPUT_NAME vulkan-1)
