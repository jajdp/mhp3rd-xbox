# The SDL3 for the console comes built, and without the file CMake looks for: this is it. Yakumo asks for it with
# find_package(SDL3), and tools/compilar.ps1 points at this folder with SDL3_DIR and at SDL's with SDL3_UWP.
if(NOT TARGET SDL3::SDL3)
    add_library(SDL3::SDL3 SHARED IMPORTED)
    set_target_properties(SDL3::SDL3 PROPERTIES
        IMPORTED_LOCATION "${SDL3_UWP}/bin/SDL3.dll"
        IMPORTED_IMPLIB "${SDL3_UWP}/lib/SDL3.lib"
        INTERFACE_INCLUDE_DIRECTORIES "${SDL3_UWP}/include")
endif()
